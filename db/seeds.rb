require "csv"

GAMES_CSV_PATH = Rails.root.join("db", "seeds", "games_db.csv")
RELEASE_GAMES_CSV_PATH = Rails.root.join("db", "seeds", "release_games.csv")

def seed
  reset_db

  create_admin
  create_users
  create_collections

  create_games(GAMES_CSV_PATH, "games/games_covers")
  create_games(RELEASE_GAMES_CSV_PATH, "games/games_releases")
end


def reset_db
  Rake::Task["db:drop"].invoke
  Rake::Task["db:create"].invoke
  Rake::Task["db:migrate"].invoke
end


def create_admin
  User.create!(
    username: "admin",
    email: "gars@gmail.com",
    password: "testtest",
    role: "admin"
  )
end


def create_users
  i = 1

  2.times do
    User.create!(
      username: "user_#{i}",
      email: "user_#{i}@email.com",
      password: "testtest",
      role: "user"
    )

    i += 1
  end
end


def create_collections
  User.where(role: "user").each do |user|
    user.collections.create!(
      title: "Сохранённые",
      collection_type: "saved"
    )
  end
end


def create_games(csv_path, cover_directory)
  CSV.foreach(
    csv_path,
    headers: true,
    encoding: "bom|utf-8"
  ) do |row|
    next unless parse_boolean(row["ready_for_seed"])

    create_game(row, cover_directory)
  end
end


def create_game(row, cover_directory)
  cover_filename = blank_to_nil(row["cover_filename"])
  cover_path = "#{cover_directory}/#{cover_filename}" if cover_filename.present?
  existing_game = Game.find_by(slug: row["key"])

  if existing_game.present?
    existing_game.update!(
      short_description: blank_to_nil(row["short_description"]),
      release_date: parse_date(row["release_date"]),
      release_status: blank_to_nil(row["release_status"]) || "released",
      release_window: blank_to_nil(row["release_window"]),
      cover_filename: cover_path
    )

    return
  end

  game = Game.create!(
    slug: row["key"],
    title: row["title"],
    description: row["description"],
    short_description: blank_to_nil(row["short_description"]),
    release_date: parse_date(row["release_date"]),
    release_status: blank_to_nil(row["release_status"]) || "released",
    release_window: blank_to_nil(row["release_window"]),
    age_rating: blank_to_nil(row["age_rating"]),
    playtime_min: parse_integer(row["playtime_min"]),
    playtime_max: parse_integer(row["playtime_max"]),
    difficulty: blank_to_nil(row["difficulty"]),
    session_length: blank_to_nil(row["session_length"]),
    has_russian: parse_boolean(row["has_russian"]),
    cover_filename: cover_path,
    cover_wide: blank_to_nil(row["cover_wide"])
  )

  create_named_relations(game.modes, row["game_modes"], Mode)
  create_named_relations(game.genres, row["genres"], Genre)
  create_named_relations(game.tags, row["tags"], Tag)
  create_named_relations(game.developers, row["developers"], Developer)
  create_named_relations(game.publishers, row["publishers"], Publisher)

  create_game_platforms(game, row["platforms"])
  create_game_series(game, row["series"], row["series_order"])
  create_game_dlcs(game, row["dlc"])
  create_game_offer(game, row)
end


def create_named_relations(collection, value, model)
  split_values(value).each do |name|
    record = model.find_or_create_by!(
      name: name
    )

    collection << record
  end
end


def create_game_platforms(game, value)
  split_values(value).each do |name|
    platform = Platform.find_or_create_by!(
      name: name
    )

    GamePlatform.create!(
      game: game,
      platform: platform,
      available: game.release_status == "released"
    )
  end
end


def create_game_series(game, series_title, series_order)
  title = blank_to_nil(series_title)

  return if title.nil?

  series = Series.find_or_create_by!(
    title: title
  )

  SeriesGame.create!(
    game: game,
    series: series,
    order_number: parse_integer(series_order)
  )
end


def create_game_dlcs(game, value)
  split_values(value, separator: ";").each do |title|
    Dlc.create!(
      game: game,
      title: title
    )
  end
end


def create_game_offer(game, row)
  store_name = blank_to_nil(
    row["primary_store"]
  )

  return if store_name.nil? || row["current_price"].blank?

  store = Store.find_or_create_by!(
    name: store_name
  )

  offer = Offer.create!(
    game: game,
    store: store,
    price: normalize_decimal(row["current_price"]),
    currency: blank_to_nil(row["currency"]),
    region: blank_to_nil(row["region"]),
    url: blank_to_nil(row["store_url"]),
    available: available_in_russia?(row["region"]),
    checked_at: parse_datetime(row["price_checked_at"])
  )

  create_price_history(
    offer,
    row["price_history"]
  )
end


def create_price_history(offer, value)
  split_values(value, separator: ";").each do |entry|
    date_value, price_value = entry.split("|", 2)

    PriceHistory.create!(
      offer: offer,
      recorded_at: parse_datetime(date_value),
      price: normalize_decimal(price_value)
    )
  end
end


def available_in_russia?(region)
  region.to_s.strip != "NOT_RU"
end


def split_values(value, separator: ",")
  return [] if value.blank?

  value
    .split(separator)
    .map(&:strip)
    .reject(&:blank?)
    .uniq
end


def blank_to_nil(value)
  return nil if value.blank?

  value.strip
end


def parse_integer(value)
  return nil if value.blank?

  value.to_i
end


def normalize_decimal(value)
  return nil if value.blank?

  value
    .to_s
    .strip
    .tr(",", ".")
end


def parse_boolean(value)
  return nil if value.blank?

  value
    .to_s
    .strip
    .casecmp?("yes")
end


def parse_date(value)
  return nil if value.blank?

  Date.parse(value)
end


def parse_datetime(value)
  return nil if value.blank?

  Time.zone.parse(value)
end


seed
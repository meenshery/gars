class WelcomeController < ApplicationController
  EDITORIAL_SELECTIONS = {
    "Выбор редакции" => %w[
      metal_gear_solid_v_the_phantom_pain
      mouthwashing
      sekiro_shadows_die_twice
      the_witcher_3_wild_hunt
      moldrise
      red_dead_redemption_2
      disco_elysium
    ],

    "Неочевидные находки" => %w[
      signalis
      norco
      the_case_of_the_golden_idol
      animal_well
      the_forgotten_city
      a_short_hike
      fran_bow
    ],

    "Лучшее из инди" => %w[
      hollow_knight
      hollow_knight_silksong
      hades
      stardew_valley
      balatro
      undertale
      terraria
      celeste
      slay_the_spire
    ],

    "Бестселлеры месяца" => %w[
      grand_theft_auto_vi
      the_legend_of_zelda_ocarina_of_time_2026
      call_of_duty_modern_warfare_4
      nba_2k27
      madden_nfl_27
      ea_sports_fc_27
      donkey_kong_bananza
    ]
  }.freeze

  def index
  end

  def about
    covers_directory = Rails.root.join(
      "app", "assets", "images", "games", "games_covers"
    )

    cover_paths = Dir.glob(covers_directory.join("*").to_s)
      .select do |path|
        File.file?(path) &&
          %w[.webp .png .jpg .jpeg .avif].include?(File.extname(path).downcase)
      end
      .map do |path|
        "games/games_covers/#{File.basename(path)}"
      end

    @main_cover_paths = cover_paths.sample(32)
    @game_of_the_week = weekly_game(cover_paths)

    games_by_slug = Game.catalog
      .where(slug: EDITORIAL_SELECTIONS.values.flatten)
      .index_by(&:slug)

    @editorial_selections = EDITORIAL_SELECTIONS.transform_values do |slugs|
      slugs.filter_map { |slug| games_by_slug[slug] }
    end
  end

  private

  def weekly_game(cover_paths)
    games = Game.catalog
      .where.not(cover_filename: [nil, ""])
      .order(:id)
      .select do |game|
        cover_paths.include?(game.catalog_cover_path)
      end

    return if games.empty?

    week = Time.current
      .in_time_zone("Moscow")
      .to_date
      .beginning_of_week(:monday)

    shuffled_games = games.shuffle(random: Random.new(2026))
    week_index = week.jd / 7

    shuffled_games[week_index % shuffled_games.length]
  end
end
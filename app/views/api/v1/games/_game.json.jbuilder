json.extract! game,
  :id,
  :slug,
  :title,
  :description,
  :short_description,
  :release_date,
  :release_window

json.release_status game.effective_release_status

if game.cover_filename.present?
  json.cover_url image_url(game.cover_filename, host: request.base_url)
else
  json.cover_url nil
end

json.platforms game.platforms do |platform|
  json.extract! platform, :id, :name
end

json.genres game.genres do |genre|
  json.extract! genre, :id, :name
end
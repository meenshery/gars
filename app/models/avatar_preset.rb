require "base64"

class AvatarPreset
  COLORS = {
    "primary" => "#2D10FF",
    "secondary" => "#3A2F8C",
    "hover" => "#533CF8",
    "active" => "#CB43FD",
    "focus" => "#47446A"
  }.freeze

  CHARACTERS = %w[
    pfp-1
    pfp-2
    pfp-3
    pfp-4
    pfp-5
  ].freeze

  DEFAULT_COLOR = "#D9D9D9"

  CHARACTER_SIZE = 44

  def self.valid?(color, character)
    COLORS.key?(color) && CHARACTERS.include?(character)
  end

  def self.asset_name(character)
    "profile/#{character}.png"
  end

  def self.svg(color, character)
    if color == "default" && character == "none"
      background = DEFAULT_COLOR
      foreground = ""
    else
      return unless valid?(color, character)

      background = COLORS.fetch(color)

      path = Rails.root.join(
        "app/assets/images",
        asset_name(character)
      )

      return unless path.file?

      encoded = Base64.strict_encode64(File.binread(path))
      offset = (100 - CHARACTER_SIZE) / 2.0

      foreground = <<~IMAGE
        <image
          x="#{offset}"
          y="#{offset}"
          width="#{CHARACTER_SIZE}"
          height="#{CHARACTER_SIZE}"
          preserveAspectRatio="xMidYMid meet"
          href="data:image/png;base64,#{encoded}"
        />
      IMAGE
    end

    <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg"
        viewBox="0 0 100 100">
        <circle cx="50" cy="50" r="50" fill="#{background}"/>
        #{foreground}
      </svg>
    SVG
  end
end
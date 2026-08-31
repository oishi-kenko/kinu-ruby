require 'kinu/geometry'
require 'kinu/http_client'

module Kinu
  class ResourceBase
    attr_reader :name, :id

    def initialize(name, id, options = {})
      @name, @id, @options = name, id, options
    end

    def uri(options)
      timestamp      = options.delete(:timestamp)
      format         = resolve_format(options)
      apply_default_quality(options, format)
      geometry       = Geometry.new(options)
      build_uri(geometry, format, timestamp)
    end

    def path(options)
      format         = resolve_format(options)
      apply_default_quality(options, format)
      geometry       = Geometry.new(options)
      build_path(geometry, format)
    end

    private

    def resolve_format(options)
      explicit_format = options.delete(:format)
      return explicit_format if explicit_format
      return :jpg if options[:original] || options[:middle]

      Kinu.config.default_format || :jpg
    end

    def apply_default_quality(options, format)
      return unless format.to_s == 'webp'
      return unless options[:quality].nil?
      return if Kinu.config.default_quality.nil?

      options[:quality] = Kinu.config.default_quality
    end

    def build_path(geometry, format)
      "/images/#{@name}/#{geometry}/#{@id}.#{format}"
    end

    def build_uri(geometry, format, timestamp)
      uri = base_uri.dup
      if @options[:ssl]
        uri.scheme = 'https'
      end

      uri.path  = build_path(geometry, format)

      uri.query = timestamp.to_s if timestamp

      uri
    end

    def base_uri
      Kinu.base_uri
    end
  end
end

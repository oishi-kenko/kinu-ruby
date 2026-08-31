require 'spec_helper'
require 'uri'

module Kinu
  RSpec.describe ResourceBase do
    let(:hostname) { 'example.com' }
    let(:upload_hostname) { 'upload.example.com' }

    before do
      Kinu.configure do |config|
        config.host = hostname
        config.upload_host = upload_hostname
        config.ssl = false
        config.port = 80
      end
    end

    after do
      Kinu.configure do |config|
        config.default_format = nil
        config.default_quality = nil
      end
    end

    describe '#uri' do
      let(:name) { 'user' }
      let(:id) { 1 }

      subject { Kinu::ResourceBase.new(name, id).uri(geometry) }

      context 'with empty geometry hash' do
        let(:geometry) { Hash.new }

        it 'raises ArgumentError' do
          expect{ subject }.to raise_error(ArgumentError)
        end
      end

      context 'with crop option' do
        let(:geometry) { { crop: true } }

        it 'raises ArgumentError' do
          expect { subject }.to raise_error(ArgumentError)
        end
      end

      context 'with width' do
        let(:width) { 100 }
        let(:geometry) { { width: width } }
        let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/w=#{width}/#{id}.jpg") }

        it 'returns uri' do
          is_expected.to eq(uri)
        end
      end

      context 'with height' do
        let(:height) { 100 }
        let(:geometry) { { height: height } }
        let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/h=#{height}/#{id}.jpg") }

        it 'returns uri' do
          is_expected.to eq(uri)
        end
      end

      context 'with manual crop option' do
        let(:height) { 100 }
        let(:width) { 100 }
        let(:width_offset) { 10 }
        let(:height_offset) { 10 }
        let(:crop_width) { 80 }
        let(:crop_height) { 80 }
        let(:assumption_width) { 100 }
        let(:geometry) do
          {
            width: width,
            height: height,
            width_offset: width_offset,
            height_offset: height_offset,
            crop_width: crop_width,
            crop_height: crop_height,
            assumption_width: assumption_width,
          }
        end
        let(:uri) do
          URI::HTTP.build(
            host: hostname,
            path: "/images/#{name}/w=#{width},h=#{height},wo=#{width_offset},ho=#{height_offset},cw=#{crop_width},ch=#{crop_height},aw=#{assumption_width}/#{id}.jpg"
          )
        end

        it 'returns uri' do
          is_expected.to eq(uri)
        end

        context 'with original' do
          let(:geometry) do
            {
              width: width,
              height: height,
              width_offset: width_offset,
              height_offset: height_offset,
              crop_width: crop_width,
              crop_height: crop_height,
              assumption_width: assumption_width,
              original: true,
            }
          end
          let(:uri) do
            URI::HTTP.build(
              host: hostname,
              path: "/images/#{name}/w=#{width},h=#{height},wo=#{width_offset},ho=#{height_offset},cw=#{crop_width},ch=#{crop_height},aw=#{assumption_width},o=true/#{id}.jpg"
            )
          end

          it 'returns uri' do
            is_expected.to eq(uri)
          end
        end
      end

      context 'with middle' do
        let(:geometry) { { middle: true } }
        let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/m=true/#{id}.jpg") }

        it 'returns uri' do
          is_expected.to eq(uri)
        end
      end

      context 'with original' do
        let(:geometry) { { original: true } }
        let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/o=true/#{id}.jpg") }

        it 'returns uri' do
          is_expected.to eq(uri)
        end
      end

      context 'when default_format is configured' do
        before do
          Kinu.configure do |config|
            config.default_format = :webp
          end
        end

        context 'with width' do
          let(:geometry) { { width: 100 } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/w=100/#{id}.webp") }

          it 'applies default format' do
            is_expected.to eq(uri)
          end
        end

        context 'with explicit format' do
          let(:geometry) { { width: 100, format: :jpg } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/w=100/#{id}.jpg") }

          it 'prefers explicit format' do
            is_expected.to eq(uri)
          end
        end

        context 'with explicit data format' do
          let(:geometry) { { width: 100, format: :data } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/w=100/#{id}.data") }

          it 'prefers explicit format' do
            is_expected.to eq(uri)
          end
        end

        context 'with original' do
          let(:geometry) { { original: true } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/o=true/#{id}.jpg") }

          it 'does not apply default format' do
            is_expected.to eq(uri)
          end
        end

        context 'with middle' do
          let(:geometry) { { middle: true } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/m=true/#{id}.jpg") }

          it 'does not apply default format' do
            is_expected.to eq(uri)
          end
        end
      end

      context 'when default_quality is configured' do
        before do
          Kinu.configure do |config|
            config.default_quality = 75
          end
        end

        context 'with width' do
          let(:geometry) { { width: 100 } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/w=100/#{id}.jpg") }

          it 'does not apply default quality to non-webp format' do
            is_expected.to eq(uri)
          end
        end

        context 'with explicit webp format' do
          let(:geometry) { { width: 100, format: :webp } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/w=100,q=75/#{id}.webp") }

          it 'applies default quality' do
            is_expected.to eq(uri)
          end
        end
      end

      context 'when default_format and default_quality are configured' do
        before do
          Kinu.configure do |config|
            config.default_format = :webp
            config.default_quality = 75
          end
        end

        context 'with width' do
          let(:geometry) { { width: 100 } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/w=100,q=75/#{id}.webp") }

          it 'applies default format and quality' do
            is_expected.to eq(uri)
          end
        end

        context 'with width, height and crop' do
          let(:geometry) { { width: 100, height: 200, crop: true } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/w=100,h=200,q=75,c=true/#{id}.webp") }

          it 'serializes quality between height and crop' do
            is_expected.to eq(uri)
          end
        end

        context 'with explicit quality' do
          let(:geometry) { { width: 100, quality: 80 } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/w=100,q=80/#{id}.webp") }

          it 'prefers explicit quality' do
            is_expected.to eq(uri)
          end
        end

        context 'with explicit format' do
          let(:geometry) { { width: 100, format: :jpg } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/w=100/#{id}.jpg") }

          it 'applies neither default format nor default quality' do
            is_expected.to eq(uri)
          end
        end

        context 'with explicit data format' do
          let(:geometry) { { width: 100, format: :data } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/w=100/#{id}.data") }

          it 'applies neither default format nor default quality' do
            is_expected.to eq(uri)
          end
        end

        context 'with original' do
          let(:geometry) { { original: true } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/o=true/#{id}.jpg") }

          it 'applies neither default format nor default quality' do
            is_expected.to eq(uri)
          end
        end

        context 'with middle' do
          let(:geometry) { { middle: true } }
          let(:uri) { URI::HTTP.build(host: hostname, path: "/images/#{name}/m=true/#{id}.jpg") }

          it 'applies neither default format nor default quality' do
            is_expected.to eq(uri)
          end
        end
      end

      context 'with timestamp' do
        subject { Kinu::ResourceBase.new(name, id).uri(width: 100, timestamp: timestamp) }

        context 'when timestamp is a Time' do
          let(:timestamp) { Time.utc(2020, 1, 1, 12, 0, 0) }

          it 'serializes with to_s' do
            expect(subject.query).to eq('2020-01-01%2012:00:00%20UTC')
          end
        end

        context 'when timestamp is a non-numeric String' do
          let(:timestamp) { '2020-01-01T12:00:00' }

          it 'keeps the string as-is' do
            expect(subject.query).to eq(timestamp)
          end
        end

        context 'when timestamp is a numeric String' do
          let(:timestamp) { '1577880000' }

          it 'keeps the string as-is' do
            expect(subject.query).to eq(timestamp)
          end
        end

        context 'when timestamp is an Integer' do
          let(:timestamp) { 1577880000 }

          it 'serializes with to_s' do
            expect(subject.query).to eq('1577880000')
          end
        end

        context 'when timestamp is nil' do
          let(:timestamp) { nil }

          it 'has no query' do
            expect(subject.query).to be_nil
          end
        end
      end
    end

    describe '#path' do
      let(:name) { 'user' }
      let(:id) { 1 }

      subject { Kinu::ResourceBase.new(name, id).path(geometry) }

      context 'with width' do
        let(:geometry) { { width: 100 } }

        it 'returns path' do
          is_expected.to eq("/images/#{name}/w=100/#{id}.jpg")
        end
      end

      context 'when default_format and default_quality are configured' do
        before do
          Kinu.configure do |config|
            config.default_format = :webp
            config.default_quality = 75
          end
        end

        context 'with width' do
          let(:geometry) { { width: 100 } }

          it 'applies default format and quality' do
            is_expected.to eq("/images/#{name}/w=100,q=75/#{id}.webp")
          end
        end

        context 'with original' do
          let(:geometry) { { original: true } }

          it 'applies neither default format nor default quality' do
            is_expected.to eq("/images/#{name}/o=true/#{id}.jpg")
          end
        end
      end
    end
  end
end

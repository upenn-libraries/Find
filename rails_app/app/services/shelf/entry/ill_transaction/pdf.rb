# frozen_string_literal: true

module Shelf
  module Entry
    class IllTransaction
      # The PDF Illiad delivers for a scan: whether it can still be downloaded, and the download itself.
      module Pdf
        PDF_SCAN_LOCATION = 'https://illiad.library.upenn.edu/illiad/PDF/'
        # How long a delivered PDF can be downloaded, counted from the transaction date.
        DOWNLOAD_WINDOW = 21.days

        # Last day a scan can be downloaded.
        #
        # @return [Time, nil]
        def expires_at
          return unless delivered?

          date + DOWNLOAD_WINDOW
        end

        # Illiad has put the PDF on its server. It stays in this status after the file is gone, so this is not the
        # same as the PDF being available.
        #
        # @return [Boolean]
        def delivered?
          scan? && request_status == Status::DELIVERED_TO_WEB
        end

        # The download window has closed.
        #
        # @return [Boolean]
        def expired?
          delivered? && expires_at < Time.current
        end

        # Returns true if the pdf scan is available for download: delivered, and still within its download window.
        def pdf_available?
          delivered? && !expired?
        end

        # Chunked download of pdf scan.
        #
        # @example
        #   file = File.new
        #   transaction.pdf do |chunk, *|
        #     file.write(chunk)
        #   end
        def pdf(&block)
          raise 'PDF not available' unless pdf_available?

          Faraday.get(pdf_url) do |req|
            req.options.on_data = block
          end
        end

        # Size of the pdf scan in bytes, as reported by the Illiad server. Makes a HEAD request so the file
        # is not downloaded.
        #
        # @return [Integer, nil] nil when the pdf is not available or the size can't be determined
        def pdf_size
          return @pdf_size if defined?(@pdf_size)

          @pdf_size = pdf_available? ? Faraday.head(pdf_url).headers['Content-Length']&.to_i : nil
        rescue Faraday::Error
          @pdf_size = nil
        end

        # @return [String] url of the pdf scan on the Illiad server
        def pdf_url
          "#{PDF_SCAN_LOCATION}#{id}.pdf"
        end
      end
    end
  end
end

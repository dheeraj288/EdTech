require 'prawn'

module BxBlockInvoice
  class PdfGeneratorService
    def initialize(order)
      @order = order
    end

    def generate
      pdf = Prawn::Document.new do |pdf|

      pdf.canvas do
        pdf.fill_color "F0F0F0"
        pdf.fill_rectangle [pdf.bounds.left, pdf.bounds.top], pdf.bounds.right, pdf.bounds.top - pdf.bounds.bottom
      end

      pdf.fill_color "000000"
      pdf.bounding_box([pdf.bounds.left, pdf.cursor], width: pdf.bounds.width) do
        
          if File.exist?(Rails.root.join('app/assets/images/edutech_logo.png'))
            pdf.image Rails.root.join('app/assets/images/edutech_logo.png'), width: 60, height: 60
          end
          pdf.move_up(25)

          # Title
          pdf.text "Invoice", size: 24, style: :bold, align: :center
      end
      pdf.move_down 20
      pdf.stroke_color "A9A9A9"
      pdf.stroke_horizontal_rule
      pdf.move_down 20

      # Order Information (Stylized)
      pdf.text "Invoice Details", size: 16, style: :bold
      pdf.move_down 10

      pdf.text "Invoice Date: #{Date.today.strftime('%d/%m/%Y')}", size: 10, style: :bold
      pdf.move_down 5

      pdf.text "Order ID: #{@order.id}", size: 10, style: :bold
      pdf.move_down 5

      pdf.text "Invoice Number: #{@order.order_number}", size: 10, style: :bold
      pdf.move_down 5

      pdf.text "Customer: #{@order.account.first_name}", size: 10, style: :bold
      pdf.move_down 5

      pdf.text "Email: #{@order.account.guardian_email}", size: 10, style: :bold
      pdf.move_down 15

      pdf.stroke_color "A9A9A9"
      pdf.stroke_horizontal_rule
      pdf.move_down 40

        # Line Items Table
        pdf.text "Order Details", size: 16, style: :bold
        pdf.table(line_item_rows, width: pdf.bounds.width) do
          row(0).font_style = :bold
          row(0).background_color = "A9A9A9"
          columns(1..2).align = :right
          cells.padding = 8
          cells.borders = [:bottom]
          cells.border_width = 1
          cells.border_color = "CCCCCC"
        end

        pdf.table(tax_summary_rows, width: pdf.bounds.width) do
            row(2).font_style = :bold
            columns(1).align = :right
            cells.padding = 8
            cells.borders = [:bottom]
            cells.border_width = 1
            cells.border_color = "CCCCCC"  # Dark gray border color
        end

        # Payment Information Table
        pdf.move_down 30
        pdf.text "Payment Information", size: 16, style: :bold
        pdf.table(payment_info_rows, width: pdf.bounds.width) do
          row(0).font_style = :bold
          row(0).background_color = "A9A9A9"
          columns(1..2).align = :right
          cells.padding = 8
          cells.borders = [:bottom]
          cells.border_width = 1
          cells.border_color = "CCCCCC"
        end

        # Footer
        pdf.move_down 20
        pdf.text "Thank you for your purchase!", size: 12, style: :italic, align: :center

        pdf.move_down 20
        pdf.bounding_box([pdf.bounds.left, pdf.bounds.bottom + 10], width: pdf.bounds.width) do
            pdf.text "niyantaedutech@gmail.com | 9929267894", size: 10, align: :right
            
        end
      end

      pdf_file = Tempfile.new([@order.id.to_s, ".pdf"])
      pdf.render_file(pdf_file.path)

      
      @order.invoice_pdf.attach(
        io: File.open(pdf_file.path),
        filename: "invoice_#{@order.id}.pdf",
        content_type: "application/pdf"
      )

      pdf_file.close
      pdf_file.unlink

    end

    private

    def line_item_rows
      [["Item", "Price"]] +
      @order.order_items.map do |item|
        [
          item.ebook.title,
          format_price(item.total_price)
        ]
      end
    end

     def payment_info_rows
      [
        ["Payment Method", "Transaction ID", "Amount Paid"],
        [@order.payment_method, @order.razorpay_order_id, format_price(@order.total)]
      ]
    end

     def tax_summary_rows
      [ 
        ["Sub Total", format_price(@order.total - (@order.total_tax || 0))],
        ["Total Tax(#{tax_rate}%)", format_price(@order.total_tax || 0)], 
        ["Grand Total", format_price(@order.total)]
      ]
    end

    def tax_rate
      BxBlockPayments::Tax&.first&.tax.to_i || 0
    end

    def format_price(price)
      "#{'%.2f' % price}"
    end
  end
end
require 'rails_helper'

RSpec.describe BxBlockAttachment::Attachment, type: :model do
  let(:role_publisher) { BxBlockRolesPermissions::Role.find_or_create_by(name: "Publisher")}
  let(:account) {FactoryBot.create(:account, role_id: role_publisher.id, full_phone_number: "8787656545")}
  let!(:attachment) { BxBlockAttachment::Attachment.create!(account: account) }

  describe "associations" do
    it { should belong_to(:account).class_name('AccountBlock::Account') }
    it { should have_one_attached(:attachment) }
  end

  describe "default values after create" do
    it "sets default values correctly" do
      expect(attachment.colour).to eq("Greyscale")
      expect(attachment.layout).to eq("Portrait")
      expect(attachment.page_size).to eq("A4")
      expect(attachment.print_sides).to eq("Both")
      expect(attachment.scale).to eq("Print all pages")
      expect(attachment.print_pages_from).to eq(1)
      expect(attachment.print_pages_to).to eq(1)
      expect(attachment.total_pages).to eq(1)
    end
  end

  describe ".not_expired" do
    it "returns attachments that are not expired" do
      not_expired_attachment = BxBlockAttachment::Attachment.not_expired
      expect(not_expired_attachment).to include(attachment)
    end
  end
end

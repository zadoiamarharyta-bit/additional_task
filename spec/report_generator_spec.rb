require 'spec_helper'
require_relative '../report_generator'
require_relative '../report_sender'

RSpec.describe ReportGenerator do
  describe '#generate' do
    it 'formats data into a string according to the template' do
      row1 = double('DataRow', user: 'Alex', action: 'login', created_at: '2024-01-01')
      row2 = double('DataRow', user: 'Maria', action: 'upload', created_at: '2024-01-02')
      data = [row1, row2]

      generator = ReportGenerator.new(data)
      expected_output = "User: Alex action: login date: 2024-01-01\nUser: Maria action: upload date: 2024-01-02"

      expect(generator.generate).to eq(expected_output)
    end

    it 'returns an empty string when data is empty' do
      generator = ReportGenerator.new([])
      expect(generator.generate).to eq("")
    end
  end
end

RSpec.describe ReportSender do
  let(:report) { "Test Report Content" }
  let(:account) { double('Account', email: 'user@example.com') }
  let(:sender) { ReportSender.new(report, account) }

  before do
    stub_const("Mailer", double('Mailer'))
  end

  describe '#send_report' do
    it 'calls Mailer.deliver with correct arguments' do
      expect(Mailer).to receive(:deliver).with(
        from: 'foo@bar.com',
        to: 'user@example.com',
        subject: 'Report',
        body: 'Test Report Content'
      )

      sender.send_report
    end
  end
end
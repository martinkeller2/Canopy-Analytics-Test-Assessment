# spec/process_spec.rb
require "rspec"
require "webmock/rspec"
require_relative "../client"
require_relative "../process"

RSpec.describe Github::Process do
  let(:token) { "fake-token" }
  let(:repo_url) { "https://api.github.com/repos/testuser/testrepo" }
  let(:client) { Github::Client.new(token, repo_url) }
  let(:process) { Github::Process.new(client) }

  describe "#issues" do
    it "fetches and prints open issues" do
      stub_request(:get, "#{repo_url}/issues")
        .with(query: hash_including({ "state" => "open", "page" => "1", "per_page" => "50" }))
        .to_return(status: 200, body: [
          { "title" => "Open Issue 1", "state" => "open", "created_at" => "2023-01-01" }
        ].to_json)

      stub_request(:get, "#{repo_url}/issues")
        .with(query: hash_including({ "state" => "open", "page" => "2" }))
        .to_return(status: 200, body: "[]")

      expect { process.issues(open: true) }.to output(
        /Open Issue 1 - open - Created at: 2023-01-01/
      ).to_stdout
    end

    it "fetches and prints closed issues" do
      stub_request(:get, "#{repo_url}/issues")
        .with(query: hash_including({ "state" => "closed", "page" => "1", "per_page" => "50" }))
        .to_return(status: 200, body: [
          { "title" => "Closed Issue 1", "state" => "closed", "closed_at" => "2023-02-01" }
        ].to_json)

      stub_request(:get, "#{repo_url}/issues")
        .with(query: hash_including({ "state" => "closed", "page" => "2" }))
        .to_return(status: 200, body: "[]")

      expect { process.issues(open: false) }.to output(
        /Closed Issue 1 - closed - Closed at: 2023-02-01/
      ).to_stdout
    end
  end
end

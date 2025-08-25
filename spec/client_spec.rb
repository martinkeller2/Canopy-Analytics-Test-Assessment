# spec/client_spec.rb
require "rspec"
require "webmock/rspec"
require_relative "../client"

RSpec.describe Github::Client do
  let(:token) { "fake-token" }
  let(:repo_url) { "https://api.github.com/repos/testuser/testrepo" }
  let(:client) { Github::Client.new(token, repo_url) }  # <-- 2 positional args

  describe "#get" do
    it "returns response from the GitHub API" do
      stub_request(:get, "#{repo_url}/issues")
        .with(headers: { "Authorization" => "Bearer #{token}" })
        .to_return(status: 200, body: [{ "title" => "Issue 1" }].to_json)

      response = client.get("/issues")
      expect(response.code).to eq(200)
      expect(JSON.parse(response.body).first["title"]).to eq("Issue 1")
    end
  end

  describe "#get_all" do
    it "fetches multiple pages until empty" do
      stub_request(:get, "#{repo_url}/issues")
        .with(query: hash_including({ "page" => "1", "per_page" => "50" }))
        .to_return(status: 200, body: [{ "title" => "Issue 1" }].to_json)

      stub_request(:get, "#{repo_url}/issues")
        .with(query: hash_including({ "page" => "2", "per_page" => "50" }))
        .to_return(status: 200, body: "[]")

      results = client.get_all("/issues")
      expect(results.size).to eq(1)
      expect(results.first["title"]).to eq("Issue 1")
    end
  end
end

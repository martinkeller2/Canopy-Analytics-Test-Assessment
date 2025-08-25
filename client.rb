require 'httparty'

module Github
  class Client
    # this class is responsible for making requests to the Github API
    # It accepts a personal access token and stores it as an instance variable.
    # It has a method called `get` that accepts a URL and returns the response
    # from the Github API

    def initialize(token, repo_url)
      # implement this method
      @token = token
      @repo_url = repo_url
    end

    def get(url)
      # this method generates the required headers that use the bearer token
      # and makes a GET request to the Github API using the provided URL.
      # It returns the response from the Github API
      # It appends the path in the url argument to the repo_url instance variable
      # to form the full URL
      HTTParty.get("#{@repo_url}#{url}", headers: headers)
    end

      #"I added a get_all method here that handles pagination generically. It loops through pages until GitHub returns an empty array."
      #"In Processor#issues, I swapped out @client.get with @client.get_all, so now we'll get all issues, not just the first 50."
      # "I kept the sorting logic exactly as before — by created date for open issues and closed date for closed issues."
      # "This design makes pagination reusable: if later we want PRs, commits, or contributors, we don't rewrite pagination logic — just reuse get_all."
    def get_all(url, params = {})

      results = []
      page = 1


      loop do
        query = params.merge({ per_page: 50, page: page })
        response = HTTParty.get(
          "#{@repo_url}#{url}",
          headers: headers,
          query: query
        )
        data = JSON.parse(response.body)
        break if data.empty?

        results.concat(data)
        puts "Fetching page #{page} with #{data.size} issues"
        page += 1
      end

      results
    end

    private


    def headers
      # this method returns the headers required to make requests to the Github API using a personal access token
      {
        'Authorization' => "Bearer #{@token}",
        'User-Agent' => 'Github Client'
      }
    end
  end
end

require 'rails_helper'

describe JsonPlaceholderService do
  subject(:service) { described_class.new }

  def stub_request(method, url, response_body, status: 200)
    allow(Faraday).to receive(:get).with(url).and_return(double(success?: status == 200, body: response_body.to_json))
    allow(JSON).to receive(:parse ).with(response_body.to_json).and_return(response_body)
  end

  describe "#fetch_user(user_name)" do
    context "when username is provided" do
      let (:user_name) { "Bret" }
      let(:response_body) do
        [
          {
            "id": 1,
            "name": "Leanne Graham",
            "username": "Bret",
            "email": "Sincere@april.biz",
            "address": {
              "street": "Kulas Light",
              "suite": "Apt. 556",
              "city": "Gwenborough",
              "zipcode": "92998-3874",
              "geo": {
                "lat": "-37.3159",
                "lng": "81.1496"
              }
            },
            "phone": "1-770-736-8031 x56442",
            "website": "hildegard.org",
            "company": {
              "name": "Romaguera-Crona",
              "catchPhrase": "Multi-layered client-server neural-net",
              "bs": "harness real-time e-markets"
            }
          }.with_indifferent_access
        ]
      end

      before do
        allow(Faraday).to receive(:get).and_return(double(success?: true, body: response_body.to_json))
        allow(JSON).to receive(:parse).with(response_body.to_json).and_return(response_body)
      end

      it "returns user data" do
        user = service.fetch_user(user_name)

        expect(user).to be_a(Hash)
        expect(user["username"]).to eq(user_name)
      end
    end
  end

  describe "#fetch_user_posts(user_id)" do
    context "when user_id is provided" do
      let (:user_id) { 1 }
      let(:response_body) do
        [
          {
            "userId": 1,
            "id": 1,
            "title": "sunt aut facere repellat provident occaecati excepturi optio reprehenderit",
            "body": "quia et suscipit\nsuscipit recusandae consequuntur expedita et cum\nreprehenderit molestiae ut ut quas totam\nnostrum rerum est autem sunt rem eveniet architecto"
          }.with_indifferent_access
        ]
      end

      before do
        allow(Faraday).to receive(:get).and_return(double(success?: true, body: response_body.to_json))
        allow(JSON).to receive(:parse).with(response_body.to_json).and_return(response_body)
      end

      it "returns posts data for the user" do
        posts = service.fetch_user_posts(user_id)

        expect(posts).to be_an(Array)
        expect(posts.first).to have_key("userId")
        expect(posts.first["userId"]).to eq(user_id)
      end
    end
  end

  describe "#fetch_post_comments(post_id)" do
    context "when post_id is provided" do
      let(:post_id) { 1 }
      let(:response_body) do
        [
          {
            "postId": 1,
            "id": 1,
            "name": "id labore ex et quam laborum",
            "email": "Eliseo@gardner.biz",
            "body": "laudantium enim quasi est quidem magnam voluptate ipsam eos\ntempora quo necessitatibus\ndolor quam autem quasi\nreiciendis et nam sapiente accusantium"
          }.with_indifferent_access
        ]
      end

      before do
        allow(Faraday).to receive(:get).and_return(double(success?: true, body: response_body.to_json))
        allow(JSON).to receive(:parse).with(response_body.to_json).and_return(response_body)
      end
      it "returns comments data for the post" do
        comments = service.fetch_post_comments(post_id)

        expect(comments).to be_an(Array)
        expect(comments.first).to have_key("postId")
        expect(comments.first["postId"]).to eq(post_id)
      end
    end
  end
end

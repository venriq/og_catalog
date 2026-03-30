defmodule OgCatalog.Workers.ProcessPageUrlTest do
  use OgCatalog.DataCase
  use Oban.Testing, repo: OgCatalog.Repo

  alias OgCatalog.Workers.ProcessPageUrl
  alias OgCatalog.OpenGraphObjects

  import OgCatalog.OpenGraphObjectsFixtures
  import Mox

  setup :verify_on_exit!

  describe "perform/1" do
    @valid_page_url "https://www.validurl.com/page.html"

    test "updates object with og_image_url and marks as processed on successful fetch" do
      open_graph_object = open_graph_object_fixture(page_url: @valid_page_url)

      expect(OpenGraphMock, :fetch, fn @valid_page_url ->
        {:ok, %OpenGraph{image: "https://www.phoenixframework.org/images/icon.svg"}}
      end)

      job = %Oban.Job{args: %{"id" => open_graph_object.id, "page_url" => @valid_page_url}}

      assert :ok = ProcessPageUrl.perform(job)

      updated_object = OpenGraphObjects.get_open_graph_object!(open_graph_object.id)
      assert updated_object.status == :processed
      assert updated_object.og_image_url == "https://www.phoenixframework.org/images/icon.svg"
    end

    test "stores error message when fetch succeeds but no image tag is present" do
      open_graph_object = open_graph_object_fixture(page_url: @valid_page_url)

      expect(OpenGraphMock, :fetch, fn @valid_page_url ->
        {:ok, %OpenGraph{image: nil, title: "Page Title"}}
      end)

      job = %Oban.Job{args: %{"id" => open_graph_object.id, "page_url" => @valid_page_url}}

      assert :ok = ProcessPageUrl.perform(job)

      updated_object = OpenGraphObjects.get_open_graph_object!(open_graph_object.id)
      assert updated_object.status == :processed
      assert updated_object.error_msg == "open graph image tag not found"
      assert updated_object.og_image_url == nil
    end

    test "marks object as failed and stores error message when fetch fails" do
      open_graph_object = open_graph_object_fixture(page_url: @valid_page_url)

      expect(OpenGraphMock, :fetch, fn @valid_page_url ->
        {:error, %OpenGraph.Error{reason: {:request_error, "non-existing domain"}}}
      end)

      job = %Oban.Job{args: %{"id" => open_graph_object.id, "page_url" => @valid_page_url}}

      assert {:error, "non-existing domain"} = ProcessPageUrl.perform(job)

      updated_object = OpenGraphObjects.get_open_graph_object!(open_graph_object.id)
      assert updated_object.status == :failed
      assert updated_object.error_msg == "non-existing domain"
    end

    test "returns error when args are invalid" do
      job = %Oban.Job{args: %{"invalid" => "args"}}

      assert {:error, _reason} = ProcessPageUrl.perform(job)
    end

    test "returns error when object does not exist" do
      job = %Oban.Job{
        args: %{"id" => "00000000-0000-0000-0000-000000000000", "page_url" => @valid_page_url}
      }

      assert_raise Ecto.NoResultsError, fn ->
        ProcessPageUrl.perform(job)
      end
    end
  end
end

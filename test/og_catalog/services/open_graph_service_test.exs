defmodule OgCatalog.Services.OpenGraphServiceTest do
  use OgCatalog.DataCase
  use Oban.Testing, repo: OgCatalog.Repo

  alias OgCatalog.Services.OpenGraphService

  describe "create_and_process/1" do
    @valid_page_url "https://www.validurl.com/page.html"

    test "creates an open_graph_object and enqueues processing job" do
      valid_attrs = %{page_url: @valid_page_url}

      assert {:ok, open_graph_object} = OpenGraphService.create_and_process(valid_attrs)
      assert open_graph_object.page_url == @valid_page_url
      assert open_graph_object.status == :pending
    end

    test "enqueues a processing job for the created object" do
      valid_attrs = %{page_url: @valid_page_url}

      {:ok, open_graph_object} = OpenGraphService.create_and_process(valid_attrs)

      assert_enqueued(
        worker: OgCatalog.Workers.ProcessPageUrl,
        args: %{"id" => open_graph_object.id, "page_url" => @valid_page_url}
      )
    end

    test "returns error when page_url is invalid" do
      invalid_attrs = %{page_url: "invalid_url"}

      assert {:error, %Ecto.Changeset{}} = OpenGraphService.create_and_process(invalid_attrs)
    end

    test "returns error when page_url is missing" do
      invalid_attrs = %{}

      assert {:error, %Ecto.Changeset{}} = OpenGraphService.create_and_process(invalid_attrs)
    end

    test "does not enqueue job when object creation fails" do
      invalid_attrs = %{page_url: "invalid_url"}

      OpenGraphService.create_and_process(invalid_attrs)

      refute_enqueued(worker: OgCatalog.Workers.ProcessPageUrl)
    end

    test "handles duplicate page_url gracefully" do
      valid_attrs = %{page_url: @valid_page_url}
      OpenGraphService.create_and_process(valid_attrs)

      assert {:error, %Ecto.Changeset{}} = OpenGraphService.create_and_process(valid_attrs)
    end
  end
end

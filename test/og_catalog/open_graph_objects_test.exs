defmodule OgCatalog.OpenGraphObjectsTest do
  use OgCatalog.DataCase

  alias OgCatalog.OpenGraphObjects

  describe "open_graph_objects" do
    alias OgCatalog.OpenGraphObjects.OpenGraphObject

    import OgCatalog.OpenGraphObjectsFixtures

    @valid_page_url "https://www.validurl.com/page.html"
    @nil_attrs %{status: nil, error_msg: nil, og_image_url: nil}

    test "list_open_graph_objects/1 returns open_graph_objects with default limit and offset" do
      open_graph_object = open_graph_object_fixture()
      assert OpenGraphObjects.list_open_graph_objects() == [open_graph_object]
    end

    test "list_open_graph_objects/1 respects limit and offset" do
      a = open_graph_object_fixture()
      b = open_graph_object_fixture()

      first_page = OpenGraphObjects.list_open_graph_objects(limit: 1, offset: 0)
      second_page = OpenGraphObjects.list_open_graph_objects(limit: 1, offset: 1)

      assert length(first_page) == 1
      assert length(second_page) == 1

      assert [hd(first_page).id, hd(second_page).id] |> Enum.sort() ==
               [a.id, b.id] |> Enum.sort()
    end

    test "get_open_graph_object!/1 returns the open_graph_object with given id" do
      open_graph_object = open_graph_object_fixture()
      assert OpenGraphObjects.get_open_graph_object!(open_graph_object.id) == open_graph_object
    end

    test "create_open_graph_object/1 with valid data creates an open_graph_object" do
      valid_attrs = %{page_url: @valid_page_url}

      assert {:ok, %OpenGraphObject{} = open_graph_object} =
               OpenGraphObjects.create_open_graph_object(valid_attrs)

      assert open_graph_object.status == :pending
      assert open_graph_object.error_msg == nil
      assert open_graph_object.page_url == @valid_page_url
      assert open_graph_object.og_image_url == nil
    end

    test "create_open_graph_object/1 with nil data returns error changeset" do
      all_nil = %{page_url: nil}
      assert {:error, %Ecto.Changeset{}} = OpenGraphObjects.create_open_graph_object(all_nil)
    end

    test "create_open_graph_object/1 with invalid page_url returns error changeset" do
      invalid_page_url = %{page_url: "this_is_an_invalid_url"}

      assert {:error, %Ecto.Changeset{}} =
               OpenGraphObjects.create_open_graph_object(invalid_page_url)
    end

    test "create_open_graph_object/1 with a duplicated page_url returns error changeset" do
      open_graph_object = open_graph_object_fixture()
      duplicated_page_url = %{page_url: open_graph_object.page_url}

      assert {:error, %Ecto.Changeset{}} =
               OpenGraphObjects.create_open_graph_object(duplicated_page_url)
    end

    test "update_open_graph_object/2 with valid data updates the open_graph_object" do
      open_graph_object = open_graph_object_fixture()
      original_page_url = open_graph_object.page_url

      update_attrs = %{
        status: :processing,
        error_msg: "some updated error_msg",
        page_url: @valid_page_url,
        og_image_url: "some updated og_image_url"
      }

      assert {:ok, %OpenGraphObject{} = open_graph_object} =
               OpenGraphObjects.update_open_graph_object(open_graph_object, update_attrs)

      assert open_graph_object.status == :processing
      assert open_graph_object.error_msg == "some updated error_msg"
      assert open_graph_object.page_url == original_page_url
      assert open_graph_object.og_image_url == "some updated og_image_url"
    end

    test "update_open_graph_object/2 with invalid data returns error changeset" do
      open_graph_object = open_graph_object_fixture()

      assert {:error, %Ecto.Changeset{}} =
               OpenGraphObjects.update_open_graph_object(open_graph_object, @nil_attrs)

      assert open_graph_object == OpenGraphObjects.get_open_graph_object!(open_graph_object.id)
    end

    test "delete_open_graph_object/1 deletes the open_graph_object" do
      open_graph_object = open_graph_object_fixture()

      assert {:ok, %OpenGraphObject{}} =
               OpenGraphObjects.delete_open_graph_object(open_graph_object)

      assert_raise Ecto.NoResultsError, fn ->
        OpenGraphObjects.get_open_graph_object!(open_graph_object.id)
      end
    end

    test "change_open_graph_object/1 returns an open_graph_object changeset" do
      open_graph_object = open_graph_object_fixture()
      assert %Ecto.Changeset{} = OpenGraphObjects.change_open_graph_object(open_graph_object)
    end
  end
end

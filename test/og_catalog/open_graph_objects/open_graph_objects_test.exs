defmodule OgCatalog.OpenGraphObjects.OpenGraphObjectTest do
  use ExUnit.Case
  alias OgCatalog.OpenGraphObjects.OpenGraphObject

  describe "insert_changeset/2" do
    test "valid page_url creates valid changeset" do
      changeset =
        OpenGraphObject.insert_changeset(
          %OpenGraphObject{},
          %{"page_url" => "https://example.com"}
        )

      assert changeset.valid?
    end

    test "http URLs are valid" do
      changeset =
        OpenGraphObject.insert_changeset(
          %OpenGraphObject{},
          %{"page_url" => "http://example.com"}
        )

      assert changeset.valid?
    end

    test "page_url is required" do
      changeset = OpenGraphObject.insert_changeset(%OpenGraphObject{}, %{})
      refute changeset.valid?
      assert errors_on(changeset).page_url
    end

    test "invalid page_url format is rejected" do
      changeset =
        OpenGraphObject.insert_changeset(
          %OpenGraphObject{},
          %{"page_url" => "not-a-url"}
        )

      refute changeset.valid?
      assert errors_on(changeset).page_url
    end

    test "only page_url field is cast" do
      changeset =
        OpenGraphObject.insert_changeset(
          %OpenGraphObject{},
          %{
            "page_url" => "https://example.com",
            "status" => :processed,
            "og_image_url" => "https://example.com/image.png"
          }
        )

      assert changeset.changes == %{page_url: "https://example.com"}
    end
  end

  describe "update_changeset/2" do
    test "updates status and og_image_url fields" do
      og_image_url = "https://example.com/image.png"

      changeset =
        OpenGraphObject.update_changeset(
          %OpenGraphObject{},
          %{
            "status" => :processed,
            "og_image_url" => og_image_url
          }
        )

      assert changeset.valid?
      assert changeset.changes.status == :processed
      assert changeset.changes.og_image_url == og_image_url
    end

    test "updates status and error_msg fields" do
      changeset =
        OpenGraphObject.update_changeset(
          %OpenGraphObject{},
          %{
            "status" => :failed,
            "error_msg" => "page not accessible"
          }
        )

      assert changeset.valid?
      assert changeset.changes.status == :failed
      assert changeset.changes.error_msg == "page not accessible"
    end

    test "page_url is not cast in update changeset" do
      changeset =
        OpenGraphObject.update_changeset(
          %OpenGraphObject{},
          %{
            "page_url" => "https://new-url.com",
            "status" => :processed
          }
        )

      refute Map.has_key?(changeset.changes, :page_url)
    end

    test "updated_at is always set to current time" do
      changeset =
        OpenGraphObject.update_changeset(
          %OpenGraphObject{},
          %{"status" => :processed}
        )

      assert changeset.changes.updated_at
      assert is_struct(changeset.changes.updated_at, DateTime)
    end

    test "updated_at is truncated to second precision" do
      changeset =
        OpenGraphObject.update_changeset(
          %OpenGraphObject{},
          %{"status" => :failed}
        )

      assert changeset.changes.updated_at.microsecond == {0, 0}
    end

    test "all status enum values are valid" do
      for status <- [:pending, :processing, :processed, :failed] do
        og_image_url = "https://example.com/image.png"

        changeset =
          OpenGraphObject.update_changeset(
            %OpenGraphObject{},
            %{"status" => status, "og_image_url" => og_image_url}
          )

        assert changeset.valid?
        assert Ecto.Changeset.get_field(changeset, :status) == status
      end
    end
  end

  defp errors_on(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {message, opts} ->
      Enum.reduce(opts, message, fn {key, value}, acc ->
        String.replace(acc, "%{#{key}}", to_string(value))
      end)
    end)
  end
end

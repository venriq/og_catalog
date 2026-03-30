defmodule OgCatalog.OpenGraphBehaviour do
  @moduledoc false

  @callback fetch(url :: String.t()) ::
              {:ok, map()} | {:error, struct()}
end

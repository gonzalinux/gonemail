defmodule Gonemail.Templates.Renderer do
  def render(template, assigns) do
    # Normalize assigns to string keys so {{ body.key }} and {{ data.key }} work
    # regardless of whether caller used atom or string keys.
    string_assigns = stringify_keys(assigns)

    subject = eval(template.subject, string_assigns)
    html_body = eval(template.html_body, string_assigns)

    {subject, html_body}
  end

  # Turns {{ path.to.var }} in the template into an EEx tag that looks the value up.
  # Values must never be spliced into the template source: EEx would execute any
  # <% %> they contain.
  defp preprocess(content) do
    Regex.replace(~r/\{\{\s*([\w.]+)\s*\}\}/, content, fn _, path ->
      "<%= Gonemail.Templates.Renderer.lookup(assigns, #{inspect(String.split(path, "."))}) %>"
    end)
  end

  # Public only so evaluated templates can call it. Missing paths return "".
  @doc false
  def lookup(assigns, keys), do: to_string(get_in(assigns, keys) || "")

  defp eval(content, string_assigns) do
    content
    |> preprocess()
    |> EEx.eval_string(assigns: string_assigns)
  end

  defp stringify_keys(map) when is_map(map) do
    Map.new(map, fn {k, v} -> {to_string(k), v} end)
  end
end

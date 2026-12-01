# frozen_string_literal: true

# Load MathJax only on pages that actually contain math (faster pages everywhere else).
#
# The theme's al_math plugin adds MathJax (~200 KB) to EVERY page when `enable_math: true`.
# This wraps its {% al_math_scripts %} tag so the script is added only when the page:
#   - has `math: true` in its front matter (force on), or
#   - contains math: $$ ... $$, \( ... \), \[ ... \], or inline $ ... $.
# Force it off on a page with `math: false`.
require "al_math"

module AlMath
  class MathScriptsTag
    MATH_PATTERN = /\$\$|\\\(|\\\[|\$[^$\n]+\$/.freeze

    alias_method :render_always, :render

    def render(context)
      page = context["page"] || {}
      flag = page["math"]
      return render_always(context) if flag == true || flag.to_s == "true"
      return "" if flag == false || flag.to_s == "false"

      content = page["content"].to_s
      content.match?(MATH_PATTERN) ? render_always(context) : ""
    end
  end
end

local stringify = pandoc.utils.stringify

local parts = {
  [2] = { "Reproducibility", "Making Experience Accumulate" },
  [5] = { "Observability", "Making Mismatches Visible" },
  [10] = { "Specification", "Giving Intent Durable Form" },
  [14] = { "Testing", "Generating Cases" },
  [15] = { "Holdouts", "Evidence the Builder Cannot Shape" },
  [16] = { "Coverage", "Mapping the Blind Spots" },
  [17] = { "Simulation", "Constructing Test Worlds" },
  [18] = { "Verification", "Making Specifications Enforceable" },
  [21] = { "Change", "Making Improvement Cumulative" },
  [24] = { "Agency", "Directing the Improvement Process" },
}

local function latex(s)
  return pandoc.RawBlock("latex", s)
end

local function part_block(part)
  local short = part[1] .. ": " .. part[2]
  local full = part[1] .. "\\\\[0.7ex]{\\Large " .. part[2] .. "}"
  return latex("\\part[" .. short .. "]{" .. full .. "}")
end

function Header(header)
  local text = stringify(header.content)

  if header.level == 2 then
    if text == "Notes" or text == "Source notes" then
      return {}
    end
    if text == "Source note" then
      header.classes:insert("unnumbered")
      header.classes:insert("unlisted")
      return header
    end
  end

  if header.level ~= 1 then
    return nil
  end

  if text:match("^Introduction:") then
    header.classes:insert("unnumbered")
    return {
      latex("\\frontmatter"),
      header,
      latex("\\markboth{Introduction: The Second Scaling Problem}{Introduction: The Second Scaling Problem}"),
    }
  end

  local number, title = text:match("^Chapter (%d+): (.+)$")
  if number then
    number = tonumber(number)
    header.content = pandoc.Inlines({ pandoc.Str(title) })
    local result = {}
    if number == 1 then
      table.insert(result, latex("\\mainmatter"))
    end
    if parts[number] then
      table.insert(result, part_block(parts[number]))
    end
    table.insert(result, header)
    return result
  end

  if text:match("^Conclusion:") then
    header.classes:insert("unnumbered")
    return {
      latex("\\cleardoublepage"),
      header,
      latex("\\markboth{Conclusion: Making Improvement Cumulative}{Conclusion: Making Improvement Cumulative}"),
    }
  end

  local appendix = text:match("^Appendix: (.+)$")
  if appendix then
    header.content = pandoc.Inlines({ pandoc.Str(appendix) })
    return { latex("\\appendix"), header }
  end

  return nil
end

function CodeBlock(block)
  if not block.classes:includes("mermaid") then
    return nil
  end

  local figure
  if block.text:match("Growing LLM context") then
    figure = "figures/llm-context-timeline.tex"
  elseif block.text:match("LLM%-visible memory resources") then
    figure = "figures/agent-memory-resources.tex"
  elseif block.text:match("Deterministic agent harness") then
    figure = "figures/coding-agent-architecture.tex"
  else
    return nil
  end

  return latex(
    "\\begin{center}\n" ..
    "\\resizebox{0.98\\textwidth}{!}{\\input{" .. figure .. "}}\n" ..
    "\\end{center}"
  )
end

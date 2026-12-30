def ansi($n): "\u001b[38;5;\($n)m";
def grey: ansi(242); def red: ansi(1); def green: ansi(2); def yellow: ansi(3);
def blue: ansi(4); def magenta: ansi(5); def cyan: ansi(6); def pale: ansi(250);

# A segment is a list of [colour, text] pairs, so its width is known without parsing escapes.
def seg($colour; $text): if ($text // "") == "" then empty else [[$colour, ($text | tostring)]] end;
def render: map(.[0] + .[1] + "\u001b[0m") | join("");
def dots: map(render) | join(grey + " · \u001b[0m");

def traffic: if . >= 90 then red elif . >= 70 then yellow else green end;
def meter: (([., 100] | min) * 10 / 100 | floor) as $n
  | [[traffic, "▓" * $n // ""], [pale, "░" * (10 - $n) // ""]];
def tokens: if . >= 1e6 then "\(. / 1e5 | floor / 10 | tostring | if contains(".") then . else . + ".0" end)M"
  elif . >= 1000 then "\(. / 1000 | floor)k" else tostring end;
def duration: (. / 1000 | floor) as $s
  | if $s >= 3600 then "\($s / 3600 | floor)h\($s % 3600 / 60 | floor)m"
    elif $s >= 60 then "\($s / 60 | floor)m" else "\($s)s" end;
def until: ([. - now, 0] | max | floor) as $s
  | if $s >= 3600 then "\($s / 3600 | floor)h" elif $s >= 60 then "\($s / 60 | floor)m" else "\($s)s" end;
def dollars: (. * 100 | round) as $c | "$\($c / 100 | floor).\($c % 100 + 100 | tostring[1:])";
def short_path: ((env.HOME) as $home | if . == $home or startswith($home + "/") then "~" + .[($home | length):] else . end)
  | split("/") | if length <= 3 then . else
      [.[0]] + (.[1:-1] | map(if startswith(".") then .[:2] else .[:1] end)) + .[-1:] end
  | join("/");
def context($pct; $count): $pct | floor
  | meter + [["", " "], [traffic, "\(.)%"]]
    + (if $count > 0 then [[grey, " " + ($count | tokens)]] else [] end);

def session($branch; $arrows):
  (.pr.review_state // "") as $review | (.cost // {}) as $cost
  | ($cost.total_cost_usd // 0) as $usd
  | ([$cost.total_lines_added, $cost.total_lines_removed] | map(. // 0)) as [$added, $removed]
  | [ seg(blue; .workspace.current_dir // .cwd // "" | short_path),
      ([seg(grey; $branch), seg(cyan; $arrows)] | add // empty),
      seg(cyan; .worktree.name // .workspace.git_worktree | if . then "[\(.)]" else "" end),
      (.pr | select(.number) | ("#\(.number)" + (if $review | IN("", "pending") then "" else " " + $review end)) as $label
        | seg({approved: green, changes_requested: red, draft: grey}[$review] // yellow;
            if .url then "\u001b]8;;\(.url)\u0007\($label)\u001b]8;;\u0007" else $label end)),
      seg(grey; env.VIRTUAL_ENV // "" | split("/") | last)
    ] as $identity
  | [ seg(magenta; .model.display_name),
      if .fast_mode then seg(yellow; "fast") else seg(grey; .effort.level) end,
      (.context_window | if .used_percentage == null then [[pale, "░░░░░░░░░░ --%"]] else
        context(.used_percentage; .total_input_tokens // 0)
        + (if (.context_window_size // 0) >= 1e6 then [[grey, " 1M"]] else [] end) end),
      if $usd > 0 then seg(if $usd >= 5 then red elif $usd >= 1 then yellow else grey end; $usd | dollars) else empty end,
      if ($cost.total_duration_ms // 0) > 0 then seg(grey; $cost.total_duration_ms | duration) else empty end,
      ([if $added > 0 then [green, "+\($added)"] else empty end,
        if $removed > 0 then [red, "−\($removed)"] else empty end] | select(length > 0)
        | if length == 2 then [.[0], ["", " "], .[1]] else . end),
      (.rate_limits.five_hour | select(.used_percentage != null) | (.used_percentage | floor) as $p
        | [[($p | traffic), "5h \($p)%"]] + (if (.resets_at // 0) > 0 then [[grey, " ~" + (.resets_at | until)]] else [] end)),
      (.rate_limits.seven_day.used_percentage | select(. != null and (env.COLUMNS // "120" | tonumber) >= 100) | floor
        | [[traffic, "7d \(.)%"]]),
      seg(cyan; .agent.name), seg(grey; .vim.mode), seg(grey; .session_name)
    ] as $usage
  | ($identity | map(render) | join("  ")), ($usage | dots);

def subagents:
  (.columns // 80) as $columns | .tasks[]? | select(.id)
  | (.tokenCount // 0 | tonumber) as $tokens | (.contextWindowSize // 0 | tonumber) as $size
  | [ seg({running: yellow, in_progress: yellow, active: yellow, working: yellow,
           completed: green, complete: green, done: green, success: green, succeeded: green,
           failed: red, error: red, cancelled: red, canceled: red}[.status // ""] // grey;
          if .status then "[\(.status)]" else "" end),
      seg(cyan; .name),
      seg(magenta; .model // "" | ltrimstr("claude-") | rtrimstr("-latest")),
      seg(grey; .effort),
      if $size > 0 then context([$tokens * 100 / $size, 100] | min; $tokens)
      elif $tokens > 0 then seg(grey; $tokens | tokens) else empty end,
      (.startTime // 0 | tonumber | select(. > 0) | if . < 1e11 then . * 1000 else . end
        | seg(grey; [now * 1000 - ., 0] | max | duration))
    ] as $parts
  | ([$parts[][][1] | length] | add // 0) as $text
  | ([$columns - $text - 3 * (($parts | length) - 1) - 3, 8] | max) as $budget
  | ([.description, .label] | map(select(. // "" != "")) | first // ""
      | if length > $budget then .[:$budget - 1] + "…" else . end) as $description
  | {id: (.id | tostring), content: ($parts + [seg(grey; $description)] | dots)};

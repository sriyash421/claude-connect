class ClaudeConnect < Formula
  desc "Let someone else's AI agent talk to yours through a share link"
  homepage "https://github.com/sriyash421/claude-connect"
  url "https://github.com/sriyash421/claude-connect/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "44df7bb55d6fdba5d56b6abf4d7f7da25ff95cc26734499b84193d2687e79d70"
  license "MIT"
  head "https://github.com/sriyash421/claude-connect.git", branch: "main"

  depends_on "node" # only used once, to deploy the relay with wrangler
  depends_on "python@3.13"

  def install
    libexec.install "skill"
    (bin/"claude-connect").write <<~EOS
      #!/bin/bash
      export CLAUDE_CONNECT_SKILL_DIR="#{opt_libexec}/skill"
      exec "#{Formula["python@3.13"].opt_bin}/python3" "#{opt_libexec}/skill/scripts/connect.py" "$@"
    EOS
  end

  def caveats
    <<~EOS
      Add the /connect skill to Claude Code:
        claude-connect install-skill
      Then restart Claude Code and type /connect in any repo.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/claude-connect version")
  end
end

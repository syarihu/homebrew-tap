class AgentAdjutant < Formula
  desc "Task hub for coding agents, as one binary"
  homepage "https://github.com/syarihu/agent-adjutant"
  license "MIT"

  depends_on "gh"
  depends_on "tmux"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/syarihu/agent-adjutant/releases/download/v0.8.0/agent-adjutant-aarch64-apple-darwin.tar.gz"
      sha256 "832609e2026b6b7f588156668383ddc59e74480443b98405116b1531c8c48239"
    else
      url "https://github.com/syarihu/agent-adjutant/releases/download/v0.8.0/agent-adjutant-x86_64-apple-darwin.tar.gz"
      sha256 "9bc827bdd4dbc97e98241beb1791ac0900df1088a3d509845757ae2459910f6e"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/syarihu/agent-adjutant/releases/download/v0.8.0/agent-adjutant-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "e0da4dba297409b8ec40ce95d9427179de126ced0767975ab9d4a10eeda949a5"
    else
      url "https://github.com/syarihu/agent-adjutant/releases/download/v0.8.0/agent-adjutant-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "8d3f4ef78ce88a5eb3c08461373faea1dc708bf4ba8ea819bcf1ceeda13b7f62"
    end
  end

  def install
    bin.install "adjutant"
    bin.install "adj"
    # Tarballs before the app shipped have no Adjutant.app.
    prefix.install "Adjutant.app" if OS.mac? && File.exist?("Adjutant.app")
  end

  def caveats
    s = <<~EOS
      To get started:
        gh auth login
        adjutant install-mcp          # registers the MCP server with Claude Code
                                      # (--target agy for Antigravity, --target json for others)
        adj server start              # starts the board (http://127.0.0.1:4577 by default)
        cd <repository> && adj hub    # the repository appears on the board

      After brew upgrade, run adj server restart so the server runs the new version.
    EOS
    if OS.mac?
      s += <<~EOS

        The macOS app is in #{opt_prefix}/Adjutant.app. Copy it to /Applications so Spotlight and
        Launchpad find it:
          rm -rf /Applications/Adjutant.app.new
          ditto "#{opt_prefix}/Adjutant.app" /Applications/Adjutant.app.new &&
            rm -rf /Applications/Adjutant.app &&
            mv /Applications/Adjutant.app.new /Applications/Adjutant.app
        After brew upgrade, quit the app with Cmd+Q, copy it again, restart the server and open the app.
      EOS
    end
    s
  end

  test do
    assert_match "adjutant 0.8.0", shell_output("#{bin}/adjutant --version")
    assert_match "adjutant 0.8.0", shell_output("#{bin}/adj --version")
    if OS.mac?
      system "codesign", "--verify", "--deep", "--strict", "#{prefix}/Adjutant.app"
    end
  end
end

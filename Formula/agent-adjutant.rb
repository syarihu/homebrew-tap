class AgentAdjutant < Formula
  desc "Task hub for coding agents, as one binary"
  homepage "https://github.com/syarihu/agent-adjutant"
  license "MIT"

  depends_on "gh"
  depends_on "tmux"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/syarihu/agent-adjutant/releases/download/v0.7.0/agent-adjutant-aarch64-apple-darwin.tar.gz"
      sha256 "e26e4cf5770428d3cbdd3064059e12fede9ff683f6b1081bce8284c65d602d88"
    else
      url "https://github.com/syarihu/agent-adjutant/releases/download/v0.7.0/agent-adjutant-x86_64-apple-darwin.tar.gz"
      sha256 "461bff109f67a6fd039d38360a6baa141c05e621da2dcb80795bc168357d46a8"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/syarihu/agent-adjutant/releases/download/v0.7.0/agent-adjutant-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "90226e7c792722880075132b0bd3706503c26adeebf6f58d996f1ffebfb8281c"
    else
      url "https://github.com/syarihu/agent-adjutant/releases/download/v0.7.0/agent-adjutant-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "d718cf04aba89ba0e6d1293822aca722c7551f3f012538f539f14387dfb6ff71"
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
    assert_match "adjutant 0.7.0", shell_output("#{bin}/adjutant --version")
    assert_match "adjutant 0.7.0", shell_output("#{bin}/adj --version")
    if OS.mac?
      system "codesign", "--verify", "--deep", "--strict", "#{prefix}/Adjutant.app"
    end
  end
end

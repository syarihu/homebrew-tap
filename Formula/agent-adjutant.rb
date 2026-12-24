class AgentAdjutant < Formula
  desc "Task hub for coding agents, as one binary"
  homepage "https://github.com/syarihu/agent-adjutant"
  license "MIT"

  depends_on "gh"
  depends_on "tmux"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/syarihu/agent-adjutant/releases/download/v0.9.0/agent-adjutant-aarch64-apple-darwin.tar.gz"
      sha256 "6dc879ab96c5dc236befa45e6646500c0b9272a3d5b965b2077d169e247e32b4"
    else
      url "https://github.com/syarihu/agent-adjutant/releases/download/v0.9.0/agent-adjutant-x86_64-apple-darwin.tar.gz"
      sha256 "c84bc91409039f8d8039cc389469ebd08ae464b8c45556108e1ded117a7314a0"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/syarihu/agent-adjutant/releases/download/v0.9.0/agent-adjutant-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "39e52554734dbed033ff42742f269faf94bd6d5dc1000d8e89318fe1e0525e34"
    else
      url "https://github.com/syarihu/agent-adjutant/releases/download/v0.9.0/agent-adjutant-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "35343fa1d850e896cd3b3a555d6a0145b80a49c52b6308bb899a080e3d22912e"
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
    assert_match "adjutant 0.9.0", shell_output("#{bin}/adjutant --version")
    assert_match "adjutant 0.9.0", shell_output("#{bin}/adj --version")
    if OS.mac?
      system "codesign", "--verify", "--deep", "--strict", "#{prefix}/Adjutant.app"
    end
  end
end

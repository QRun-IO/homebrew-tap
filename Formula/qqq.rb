# frozen_string_literal: true

# qqq: the QQQ command-line client and terminal UI (qqq ui) in one binary.
# Kept in qqq-cli at docs/packaging/homebrew-tap/Formula/qqq.rb; scripts/update-packaging.mjs fills
# version and sha256 from the SHA256SUMS of a Gitea release; the release workflow then copies it to the tap.
class Qqq < Formula
  desc "Command-line client and terminal UI for QQQ applications"
  homepage "https://git.kof22.com/QRun-IO/qqq-cli"
  version "1.4.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://git.kof22.com/QRun-IO/qqq-cli/releases/download/v#{version}/qqq-darwin-arm64"
      sha256 "1006409ca43653d10a0cdf9eafab3c5952ab7841b0525d67e3cee334d23c40a6"
    end
    on_intel do
      url "https://git.kof22.com/QRun-IO/qqq-cli/releases/download/v#{version}/qqq-darwin-x64"
      sha256 "617053fc61270dc5451ed698983b9145eede68dbfef2d241efc91da5aa191ce3"
    end
  end

  on_linux do
    on_arm do
      url "https://git.kof22.com/QRun-IO/qqq-cli/releases/download/v#{version}/qqq-linux-arm64"
      sha256 "32097b7e28f097739db238cb48b25a6e5f00ba90a9c86ae79d96ee0e6a3fb162"
    end
    on_intel do
      url "https://git.kof22.com/QRun-IO/qqq-cli/releases/download/v#{version}/qqq-linux-x64"
      sha256 "418b80b2f5deafcb99f1f889734dc6ec4ce9f613c3d04abe3a4484aeef3f1149"
    end
  end

  def install
    binary = Dir["qqq-*"].first
    chmod 0755, binary # downloads arrive without the execute bit; completions below run the binary
    bin.install binary => "qqq"
    generate_completions_from_executable(bin/"qqq", "completion", shells: [:bash, :fish])
    # `qqq completion zsh` is an eval script; an fpath file needs the #compdef form
    (zsh_completion/"_qqq").write <<~ZSH
      #compdef qqq
      local -a candidates
      candidates=("${(@f)$(qqq __complete -- "${words[@]:1:$CURRENT-1}" 2>/dev/null)}")
      compadd -- "${candidates[@]}"
    ZSH
  end

  def caveats
    <<~EOS
      qqq ui opens the terminal UI (bundled in this binary). Sign in first:
        qqq login --server https://your-qqq-server
    EOS
  end

  test do
    # the release binaries carry the terminal UI; a CLI-only build here would be a packaging mistake
    assert_match(/qqq #{Regexp.escape(version.to_s)} \(.* binary with ui/, shell_output("#{bin}/qqq --version"))
    assert_match "table", shell_output("#{bin}/qqq __complete -- ta")
  end
end

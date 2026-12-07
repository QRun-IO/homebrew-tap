# frozen_string_literal: true

# qqq: the QQQ command-line client and terminal UI (qqq ui) in one binary.
# Kept in qqq-cli at docs/packaging/homebrew-tap/Formula/qqq.rb; scripts/update-packaging.mjs fills
# version and sha256 from the SHA256SUMS of a Gitea release; the release workflow then copies it to the tap.
class Qqq < Formula
  desc "Command-line client and terminal UI for QQQ applications"
  homepage "https://git.kof22.com/QRun-IO/qqq-cli"
  version "1.1.3"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://git.kof22.com/QRun-IO/qqq-cli/releases/download/v#{version}/qqq-darwin-arm64"
      sha256 "e6a5c479478d59a707f61f38f929f5f5017428434a394228cc21239c6b3de231"
    end
    on_intel do
      url "https://git.kof22.com/QRun-IO/qqq-cli/releases/download/v#{version}/qqq-darwin-x64"
      sha256 "7ca01be8938b4d4c3dbed26c5ca3a4f58ae6ea5e73ce5e5d8b17137c7db49878"
    end
  end

  on_linux do
    on_arm do
      url "https://git.kof22.com/QRun-IO/qqq-cli/releases/download/v#{version}/qqq-linux-arm64"
      sha256 "60a9acfb0674017f735f0e1cae175c1bea806a6b6390f12f18c56d9ed9f9d296"
    end
    on_intel do
      url "https://git.kof22.com/QRun-IO/qqq-cli/releases/download/v#{version}/qqq-linux-x64"
      sha256 "d8a3191f16ed7a849856cc08c4ef3841ae25861bdb7279c24db326dd3e771be3"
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

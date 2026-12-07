# frozen_string_literal: true

# qqq: the QQQ command-line client and terminal UI (qqq ui) in one binary.
# Kept in qqq-cli at docs/packaging/homebrew-tap/Formula/qqq.rb; scripts/update-packaging.mjs fills
# version and sha256 from the SHA256SUMS of a Gitea release; the release workflow then copies it to the tap.
class Qqq < Formula
  desc "Command-line client and terminal UI for QQQ applications"
  homepage "https://git.kof22.com/QRun-IO/qqq-cli"
  version "1.1.2"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://git.kof22.com/QRun-IO/qqq-cli/releases/download/v#{version}/qqq-darwin-arm64"
      sha256 "15a83a069a4ba3d0846d740b479fb1fed3dbca5e3a8c01e105c86323d3acfc55"
    end
    on_intel do
      url "https://git.kof22.com/QRun-IO/qqq-cli/releases/download/v#{version}/qqq-darwin-x64"
      sha256 "9a8ad36d6e3f3ba496c9341570efa4fb2ce6aa2f3abbb58038d2bbfbf4bc28be"
    end
  end

  on_linux do
    on_arm do
      url "https://git.kof22.com/QRun-IO/qqq-cli/releases/download/v#{version}/qqq-linux-arm64"
      sha256 "880a4803f07ff2c38b16b27c2712f2d3dd64560cfe9455485ec8a7a553b1edd4"
    end
    on_intel do
      url "https://git.kof22.com/QRun-IO/qqq-cli/releases/download/v#{version}/qqq-linux-x64"
      sha256 "9194de3824c514774fc6651b9e2ee155c39c62520dd1c618281b6ea2bca86b5e"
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

class Timestamp < Formula
  desc "Example timestamp script - prints the current time (ISO-8601 UTC by default)"
  homepage "https://github.com/JoRiviera/homebrew-tap-example"
  url "https://github.com/JoRiviera/homebrew-tap-example.git",
      using:    :git,
      tag:      "scripts/timestamp/0.1.1",
      revision: "0000000000000000000000000000000000000000"
  version "0.1.1"

  def install
    # The repo is checked out into buildpath; install the script as a binary
    bin.install "scripts/timestamp.sh" => "timestamp"
    chmod 0755, bin/"timestamp"
  end

  test do
    # Output is dynamic (the current time), so assert on structure, not value.
    # Default: ISO-8601 UTC, e.g. 2026-07-08T13:45:12Z
    assert_match(/\A\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z\z/, shell_output("#{bin}/timestamp").strip)
    # --epoch: unix seconds, digits only
    assert_match(/\A\d+\z/, shell_output("#{bin}/timestamp --epoch").strip)
    # --help smoke check
    assert_match "Usage:", shell_output("#{bin}/timestamp --help")
  end
end

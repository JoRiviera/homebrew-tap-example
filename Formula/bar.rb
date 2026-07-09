class Bar < Formula
  desc "Example bar script - prints 'foo' when input is 'bar', otherwise 'blah'"
  homepage "https://github.com/JoRiviera/homebrew-tap-example"
  url "https://github.com/JoRiviera/homebrew-tap-example.git",
      using:    :git,
      tag:      "scripts/bar/0.1.0",
      revision: "86f363fc0951876bd3a2ecb54da719d4d024d4d5"
  version "0.1.0"

  def install
    # The repo is checked out into buildpath; install the script as a binary
    bin.install "scripts/bar.sh" => "bar"
    chmod 0755, bin/"bar"
  end

  test do
    # Test that the command works and produces expected output
    assert_equal "foo", shell_output("#{bin}/bar bar").strip
    assert_equal "blah", shell_output("#{bin}/bar test").strip
    assert_equal "blah", shell_output("#{bin}/bar").strip
  end
end

class Foo < Formula
  desc "Example foo script - prints 'bar' when input is 'foo', otherwise 'blah'"
  homepage "https://github.com/JoRiviera/homebrew-tap-example"
  url "https://github.com/JoRiviera/homebrew-tap-example.git",
      using:    :git,
      tag:      "scripts/foo/0.1.0",
      revision: "0000000000000000000000000000000000000000"
  version "0.1.0"

  def install
    # The repo is checked out into buildpath; install the script as a binary
    bin.install "scripts/foo.sh" => "foo"
    chmod 0755, bin/"foo"
  end

  test do
    # Test that the command works and produces expected output
    assert_equal "bar", shell_output("#{bin}/foo foo").strip
    assert_equal "blah", shell_output("#{bin}/foo test").strip
    assert_equal "blah", shell_output("#{bin}/foo").strip
  end
end

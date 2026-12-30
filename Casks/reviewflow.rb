cask "reviewflow" do
  version "3.4.0"
  sha256 "6e978e01f94e575b5a24d82e64a3ea6f5d09a52ab88cf2b2dcff175ffafccc5d"

  url "https://github.com/oshvartz/homebrew-reviewflow/releases/download/v#{version}/reviewFlow_#{version}_aarch64.dmg"

  name "reviewFlow"
  desc "Client-side GitHub PR review tool with IDE-like 4-pane layout"
  homepage "https://github.com/oshvartz/review_flow"

  app "reviewFlow.app"

  # The app is not notarized. While macOS keeps it quarantined, it is blocked on first
  # launch or opens to a blank window. See "What the install does" in the README.
  # If macOS denies the change, the install still completes and the command can be run by hand.
  postflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{appdir}}/reviewFlow.app"],
        must_succeed: false
  end
end

cask "reviewflow" do
  version "3.4.1"
  sha256 "519186a2200d609cd592591d345085c9392c40612525d917c665c8dff62e9110"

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

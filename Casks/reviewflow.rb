cask "reviewflow" do
  version "3.3.0"
  sha256 "f1ccae5afb6d38812031ee5effbbad6bc316868ed9a867e971808e73d84a9203"

  url "https://github.com/oshvartz/homebrew-reviewflow/releases/download/v#{version}/reviewFlow_#{version}_aarch64.dmg"

  name "reviewFlow"
  desc "Client-side GitHub PR review tool with IDE-like 4-pane layout"
  homepage "https://github.com/oshvartz/review_flow"

  app "reviewFlow.app"
end

enum CreatorCenterSection {
  account,
  points,
  share,
  tips,
  publicProfile,
  videoLibrary,
  reels,
}

class CreatorCenterScreenArgs {
  const CreatorCenterScreenArgs({
    this.highlightedSection = CreatorCenterSection.account,
  });

  final CreatorCenterSection highlightedSection;
}

class CreatorAccountScreenArgs {
  const CreatorAccountScreenArgs({
    this.highlightedSection = CreatorCenterSection.account,
    this.sourceLabel,
  });

  final CreatorCenterSection highlightedSection;
  final String? sourceLabel;
}

class CreatorShareWinScreenArgs {
  const CreatorShareWinScreenArgs({
    this.sourceLabel,
    this.highlightPointsShortcut = false,
  });

  final String? sourceLabel;
  final bool highlightPointsShortcut;
}

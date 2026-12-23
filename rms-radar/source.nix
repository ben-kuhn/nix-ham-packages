{ fetchFromGitHub, src ? null }:
if src != null then src else fetchFromGitHub {
  owner = "ben-kuhn";
  repo = "rms-radar";
  rev = "f2da7432b9c4e4b8fea9f388db81af88d267a6d6";
  hash = "sha256-KeEfbkjEzF0fEeAhl5MThsI3m0NCSUpGpi70VORO0zM=";
}

{ fetchFromGitHub, src ? null }:
if src != null then src else fetchFromGitHub {
  owner = "ben-kuhn";
  repo = "rms-radar";
  rev = "e4a6d78a9429346c5952c8ee993cea4302f141da";
  hash = "sha256-GJkyqU1D/GjxptIGHPHsIFd6gN8Z3hGlnJYsf+7Pohk=";
}

{ fetchFromGitHub, src ? null }:
if src != null then src else fetchFromGitHub {
  owner = "ben-kuhn";
  repo = "rms-radar";
  rev = "2940825d64bca0e5a013024d1650f7d39b1b2cfa";
  hash = "sha256-eEmn06suy9uVRMbZZkqdRFFjGZmTbNGVOp7Pvd/njjc=";
}

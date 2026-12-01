{ fetchFromGitHub, src ? null }:
if src != null then src else fetchFromGitHub {
  owner = "ben-kuhn";
  repo = "rms-radar";
  rev = "4f4aaa2aadb9cd44a77421682a9780cd01270cdb";
  hash = "sha256-Ko+Bu5Mw8YA3FYyilrw6BBxTwY7eIWKdfekZj+423Bk=";
}

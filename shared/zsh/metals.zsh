# Metals helpers. Sourced by shared/zsh/zshrc; can also be sourced on its own from a ~/.zshrc that is not linked to this repo.

# Reset Metals for the sbt project in the current dir, when it shows "no build target" / "Empty build targets".
# Wipes Metals/Bloop state, then regenerates .bloop/ itself (Metals doesn't always re-import on its own).
# SBT_BLOOP_VERSION must match the Bloop server Metals uses (Metals 1.6.9 -> Bloop 2.1.2).
metals_reset() {
  if [[ ! -f build.sbt ]]; then
    echo 'metals_reset: no build.sbt here; run it from the root of an sbt project' >&2
    return 1
  fi
  local version="${SBT_BLOOP_VERSION:-2.1.2}"

  echo '==> Stopping the Bloop server'
  command -v bloop >/dev/null && bloop exit >/dev/null 2>&1

  echo '==> Removing .metals, .bloop, .bsp and generated metals.sbt files'
  rm -rf .metals .bloop .bsp
  # Only Metals' own files under project/: a meta-build can have real (tracked) files there
  find project -name metals.sbt -delete
  find project -type d \( -name .bloop -o -name .bsp -o -name .metals \) -prune -exec rm -rf {} +

  echo "==> Adding sbt-bloop $version (provides bloopInstall)"
  echo "addSbtPlugin(\"ch.epfl.scala\" % \"sbt-bloop\" % \"$version\")" > project/metals.sbt

  echo '==> Generating .bloop/ (sources classifier lets go-to-definition open library code)'
  sbt -batch -Dbloop.export-jar-classifiers=sources bloopInstall || return 1

  echo "==> Done: $(ls .bloop/*.json | wc -l | tr -d ' ') Bloop configs. Restart the language server in your editor."
}

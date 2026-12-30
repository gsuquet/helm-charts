# shellcheck shell=bash

chart_folders() {
  find charts -mindepth 2 -maxdepth 2 -name Chart.yaml -exec dirname {} \; | LC_ALL=C sort
}

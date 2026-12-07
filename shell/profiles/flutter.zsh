path=(
  "$HOME/Documents/GitHub/flutter/bin"(N-/)
  # Adds executables such as "flutterfire", which is installed via "dart pub global activate <package_name>".
  # https://firebase.google.com/docs/flutter/setup
  "$HOME/.pub-cache/bin"(N-/)
  $path
)

#
# https://dart.dev/tools/dart-tool
#

alias dfa='dart fix --apply'
alias dfd='dart format .'
alias drbrb='dart run build_runner build'
alias drbrw='dart run build_runner watch'

#
# https://docs.flutter.dev/reference/flutter-cli#flutter-commands
#

alias fa='flutter analyze'
alias fc='flutter clean'
alias fcp='flutter create --platforms android,ios delete_me' # Useful for checking the structure of modern projects and the contents of files, especially those in the android and ios folders.
alias fd='flutter doctor'
alias fds='flutter devices'
alias fpa='flutter pub add'
alias fpcg='flutter pub cache gc --force'
alias fpg='rm -f pubspec.lock ios/Runner.xcworkspace/xcshareddata/swiftpm/Package.resolved && flutter pub get'
alias fpo='flutter pub outdated'
alias fpr='flutter pub remove'
alias fpu='flutter pub upgrade --major-versions --tighten'
alias fri='flutter run --device-id'
alias fv='flutter --version'

#
# https://developer.apple.com/xcode
#

alias xc='open ios/*.xcworkspace'

#
# Miscellaneous
#

fu() {
  flutter upgrade --force || return
  if [[ -f pubspec.yaml && -z "$(git status --porcelain 2>&1)" ]]
  then
    dart migrate --apply
  fi
}

my_flutter() {
  rm -f pubspec.lock ios/Runner.xcworkspace/xcshareddata/swiftpm/Package.resolved &&
  flutter pub get &&
  (! grep --quiet "build_runner:" pubspec.yaml || dart run build_runner build) &&
  dart fix --apply &&
  # Format only the Dart files that Git does not ignore, because
  # `dart format .` also formats third-party sources in build/ and fails on
  # the ones that it cannot parse.
  git ls-files -z --cached --others --exclude-standard -- '*.dart' |
    xargs --null dart format &&
  flutter analyze
}

ai() {
  open -a ChatGPT
  open -a Claude
  open -a Copilot
  open -a Gemini
  open -a Perplexity
}

#
# https://git-scm.com
#

gg() {
  if [[ -n "$1" ]]
  then
    git switch "$1"
  else
    git switch develop || git switch main || git switch master
  fi &&
  { git branch | grep --invert-match \* | xargs --no-run-if-empty git branch --delete --force || true; } &&
  git clean --force -d &&
  git reset --hard &&
  git pull --all --rebase --recurse-submodules &&
  git submodule update --force --init --recursive --remote &&
  git submodule foreach --recursive git clean --force -d &&
  git stash clear
}

#
# https://antigravity.google
#

a() {
  antigravity-ide "${@:-.}"
}

#
# https://developers.google.com/speed/webp
#

# With no arguments, converts every JPEG/PNG under the current directory recursively.
# With arguments, converts the given files.
cw() {
  setopt local_options extended_glob
  (( $# )) || set -- (#i)**/*.(jpg|jpeg|png)(N)

  local file output_file
  for file in "$@"
  do
    output_file="${file:r}.webp"
    cwebp -quiet -z 9 -mt "$file" -o "$output_file" && rm "$file" && echo "$output_file"
  done
}

# With no arguments, converts every WebP under the current directory recursively.
# With arguments, converts the given files.
dw() {
  setopt local_options extended_glob
  (( $# )) || set -- (#i)**/*.webp(N)

  local file output_file
  for file in "$@"
  do
    output_file="${file:r}.png"
    dwebp -quiet -mt "$file" -o "$output_file" && rm "$file" && echo "$output_file"
  done
}

#
# https://formulae.brew.sh/formula/jpegoptim
#

# With no arguments, optimizes JPEGs under the current directory recursively.
# With arguments, passes them to jpegoptim as they are.
jo() {
  setopt local_options extended_glob
  (( $# )) || set -- (#i)**/*.(jpg|jpeg)(N)
  (( $# )) || return 0
  jpegoptim --all-progressive --strip-all --totals "$@"
}

#
# https://formulae.brew.sh/formula/oxipng
#

# Keep this as a function, not an alias. Zsh expands aliases when a function is defined, not when it runs,
# so functions in profiles sourced earlier (e.g., asc in android.zsh) would fail with "command not found: op".
#
# With no arguments, optimizes PNGs under the current directory recursively.
# With arguments, passes them to oxipng as they are.
op() {
  (( $# )) || set -- --recursive .
  oxipng --opt max --strip all --alpha "$@"
}

#
# Misc functions
#

clean() {
  delete_ds_store ~

  # Deletes Chrome RLZ.
  rm -fr "$HOME/Library/Application Support/Google/RLZ"

  # Deletes folders and files for Android development.
  find ~/.android/avd -type f -name 'cache.img*' -delete
  rm -f ~/.android/*.lock
  rm -f ~/.android/modem-nv-ram-*
  rm -f ~/.emulator_console_auth_token
  rm -f ~/Library/Android/sdk/.knownPackages
  rm -fr ~/.android/breakpad
  rm -fr ~/.android/build-cache
  rm -fr ~/.android/cache
  rm -fr ~/Library/Android/sdk/.downloadIntermediates
  rm -fr ~/Library/Android/sdk/.temp

  # Deletes folders and files for iOS development.
  rm -fr ~/.swiftpm

  # Deletes folders and files for Dart development.
  rm -fr ~/.dart
  rm -fr ~/.dartServer
  rm -fr ~/.flutter
  rm -fr ~/.pub-cache

  (
    cd ~

    # Deletes folders in the home folder.
    folders=(
      .bash_sessions
      .dvdcss
      .gradle
      .hawtjni
      .lemminx
      .m2
      .oracle_jre_usage
      .zsh_sessions
      .Trash
      Downloads
      Movies
      Music
      Pictures
    )

    rm -fr "${folders[@]}"

    # Deletes files in the home folder.
    files=(
      .bash_history
      .CFUserTextEncoding
      .viminfo
      .zsh_history
    )
    rm -f "${files[@]}"
  )
}

clean_chrome() {
  (
    cd "$HOME/Library/Application Support/Google/Chrome/Default"

    files=(
      *-journal
      *.bak
      *.old
      Cookies
      Favicons
      "Google Profile Picture.png"
      History
      LOCK
      LOG
      "Top Sites"
      "Visited Links"
    )
    rm -f "${files[@]}"

    dirs=(
      AutofillAiModelCache
      GPUCache
      Sessions
    )
    rm -fr "${dirs[@]}"
  )
}

delete_ds_store() {
  local target="${1:-/}"
  if [[ -w "$target" ]]
  then
    find "$target" -type f -name .DS_Store -delete 2>/dev/null
  else
    sudo find "$target" -type f -name .DS_Store -delete 2>/dev/null
  fi
}

l() {
  clear
  ls -dFGhl .[^.]*(N) 2>/dev/null && echo
  ls -dFGhl *(N) 2>/dev/null
}

# Stands for "makedir and cd".
mkdircd() {
  if [[ $# -lt 1 ]]
  then
    echo "Usage: $0 <directory>"
    return 1
  fi

  mkdir -p "$1" && cd "$1"
}

my_ai() {
  # Percent-encodes the whole clipboard, including inner newlines, so characters such as &, #, and ? stay in the query.
  local query=$(pbpaste | jq --raw-input --raw-output --slurp 'sub("\n+$"; "") | @uri')
  local urls=(
    "https://chatgpt.com/?q=$query"
    "https://claude.ai/?q=$query"
    "https://copilot.microsoft.com/?q=$query"
    "https://grok.com/?q=$query"
    "https://www.google.com/?hl=en&udm=50&q=$query"
    "https://www.perplexity.ai/?q=$query"
  )
  open "${urls[@]}"
}

# With no arguments, converts every MP4 and MOV under the current directory recursively.
# With arguments, converts the given files.
my_ffmpeg() {
  setopt local_options extended_glob
  (( $# )) || set -- (#i)**/*.(mp4|mov)(N)

  local file output temp exit_status=0
  for file in "$@"
  do
    if [[ ! -f "$file" ]]
    then
      echo "$0: $file: No such file" >&2
      exit_status=1
      continue
    fi

    output="${file:r}.mp4"
    temp="$(mktemp --dry-run).mp4"
    if ffmpeg -i "$file" "$temp"
    then
      [[ "$file" != "$output" ]] && rm -f "$file"
      mv "$temp" "$output"
    else
      rm -f "$temp"
      exit_status=1
    fi
  done

  return $exit_status
}

my_find() {
  if [[ $# -lt 1 ]]
  then
    echo "Usage: $0 <file-or-directory>"
    return 1
  fi

  find . -iname "*$1*" 2>/dev/null
}

my_open_port() {
  if [[ $# -lt 1 ]]
  then
    echo "Usage: $0 <port>"
    return 1
  fi

  lsof -i:$1 -t | xargs --no-run-if-empty kill
}

up() {
  _update_android
  _update_antigravity
  _update_brew
  _update_flutter
  _update_gcloud
  _update_gitignore
  _update_node
  _update_skills
  _update_uv
}

_update_android() {
  android update
  android sdk update
  android skills add --all
}

_update_antigravity() {
  agy update
  antigravity-ide --update-extensions
}

_update_brew() {
  if [[ -w "${HOMEBREW_PREFIX:-/opt/homebrew}" ]]
  then
    # https://docs.brew.sh/Manpage
    brew upgrade --greedy --yes
    brew autoremove
    brew doctor
  fi
}

_update_flutter() {
  if command -v flutter >/dev/null
  then
    # https://docs.flutter.dev/install/upgrade#upgrade-the-flutter-sdk
    flutter upgrade
    flutter doctor
  fi
}

_update_gcloud() {
  # https://cloud.google.com/cli
  gcloud components update --quiet
}

# Regenerates the global gitignore from the latest templates, followed by ~/.config/git/ignore.custom if it exists.
# Add your own patterns to ignore.custom, because this function replaces ~/.config/git/ignore.
# https://github.com/github/gitignore/tree/main/Global
_update_gitignore() {
  mkdir -p ~/.config/git
  {
    curl --fail --silent --show-error "https://raw.githubusercontent.com/github/gitignore/main/Global/{JetBrains,macOS,Xcode}.gitignore"
    cat ~/.config/git/ignore.custom 2>/dev/null
  } > ~/.config/git/ignore
}

_update_node() {
  # https://github.com/Schniz/fnm
  fnm install --lts --use &&
    fnm default lts-latest &&
    fnm list | awk '$2 ~ /^v[0-9]/ && !/default/ {print $2}' | xargs --no-run-if-empty --max-args=1 fnm uninstall
  # https://docs.npmjs.com/cli/commands/npm-install
  npm install --global @google/clasp@latest firebase-tools@latest
}

# https://github.com/vercel-labs/skills
_update_skills() {
  # Removes all the skills.
  # npx --yes skills remove --all --global --yes

  # https://firebase.google.com/docs/ai-assistance/agent-skills
  # npx --yes skills add firebase/agent-skills --all --global --yes

  # https://github.com/google/skills
  # npx --yes skills add google/skills --global --agent universal # You manually select "gemini-api" and "firebase-basics".

  # https://docs.flutter.dev/ai/agent-skills
  # npx --yes skills add dart-lang/skills --all --global --yes
  # npx --yes skills add flutter/skills --all --global --yes

  # https://github.com/vercel-labs/skills
  npx --yes skills update --global --yes
}

_update_uv() {
  # https://github.com/astral-sh/uv?tab=readme-ov-file#installation
  uv self update
  uv python uninstall --all
  uv python install --default
}

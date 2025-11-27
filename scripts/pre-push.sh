#!/bin/sh

# Check if the package.json file exists
PACKAGE_FILE="package.json"
if [ ! -f "$PACKAGE_FILE" ]; then
  echo "🚨 Error: $PACKAGE_FILE not found in the root directory."
  exit 1
fi

# Get the last commit message
LAST_COMMIT_MSG=$(git log -1 --pretty=%B)

# Check if the package.json file was modified in the last commit
if git diff --name-only HEAD^ HEAD | grep -q "$PACKAGE_FILE"; then
  # package.json was changed, so we don't need to explicitly check the version
  # because any change to the file is usually for a version update.
  # If you want a more strict check, you would compare the version before and after the commit.
  # For simplicity, we assume if it's changed, the developer has handled it.
  echo "✅ Detected changes to $PACKAGE_FILE in the last commit. Proceeding with push."
else
  # package.json was NOT changed.
  # Now, we need to check if any *other* files that typically constitute a code change (like source files) were modified.
  
  # Check if source files (e.g., .js, .ts, .mjs, .jsx, .tsx) were modified
  if git diff --name-only HEAD^ HEAD | grep -E '\.(js|ts|mjs|jsx|tsx|css|scss|html|py|go|java|c|cpp)$' > /dev/null; then
    echo "--------------------------------------------------------"
    echo "🛑 **PUSH REJECTED: PACKAGE VERSION NOT UPDATED**"
    echo "--------------------------------------------------------"
    echo "Your commit(s) include code changes, but the package version"
    echo "in **$PACKAGE_FILE** was **NOT** updated."
    echo ""
    echo "Please update the **\"version\"** field in $PACKAGE_FILE,"
    echo "commit the change, and try pushing again."
    echo "--------------------------------------------------------"
    exit 1
  else
    # No code changes and no package.json changes, e.g., only a README update
    echo "ℹ️ No relevant code or package changes detected. Allowing push."
  fi
fi

# If the script reaches here, the push is allowed
exit 0
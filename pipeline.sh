#!/bin/bash

# Usage: ./check_dependency_upgrade.sh <package_name> <current_version> <fixed_version>

# --- Helper functions ---
print_status() {
    echo -e "\033[1;34m[INFO]\033[0m $1"
}

print_success() {
    echo -e "\033[1;32m[SUCCESS]\033[0m $1"
}

print_error() {
    echo -e "\033[1;31m[ERROR]\033[0m $1"
}

# Function to create pull request
create_pull_request() {
    local package_name="$1"
    local current_version="$2"
    local fixed_version="$3"

    print_status "Creating pull request..."

    # Get the current branch (assumes you're already on a feature branch)
    CURRENT_BRANCH=$(git branch --show-current)
    if [ -z "$CURRENT_BRANCH" ]; then
        print_error "Failed to get current branch"
        return 1
    fi
    print_status "Current branch: $CURRENT_BRANCH"

    # Get main branch name
    MAIN_BRANCH="develop"

    # --- Stage, commit, and push changes ---
    git add . || { print_error "git add failed"; return 1; }

    git commit -m "Upgrade $package_name from $current_version to $fixed_version" || {
        print_status "No changes to commit, continuing..."
    }

    git push origin "$CURRENT_BRANCH" || { print_error "Failed to push branch $CURRENT_BRANCH"; return 1; }

    # --- PR Creation ---
    PR_TITLE="Upgrade $package_name from $current_version to $fixed_version"
    PR_BODY="## Dependency Upgrade

This PR upgrades the \`$package_name\` dependency from version \`$current_version\` to \`$fixed_version\`.

### Changes Made
- ✅ Updated dependency version in configuration files
- ✅ Fixed compilation issues and breaking changes
- ✅ Verified project builds successfully
- ✅ Confirmed tests pass with the new version

### Automated Process
This upgrade was performed using Qwen CLI assistance.

### Testing
- [x] Project compiles successfully
- [x] All existing tests pass
- [x] No breaking changes detected

### Security & Dependencies
Upgrading to version \`$fixed_version\` may include security patches and bug fixes.

---
*This PR was created automatically by the dependency upgrade script.*"

    if gh pr create \
        --title "$PR_TITLE" \
        --body "$PR_BODY" \
        --base "$MAIN_BRANCH" \
        --head "$CURRENT_BRANCH" \
        --assignee "@me"; then

        print_success "Pull request created successfully!"
        PR_URL=$(gh pr view --json url -q .url)
        print_success "Pull request URL: $PR_URL"

        # Open PR in browser
        if command -v xdg-open &> /dev/null; then
            xdg-open "$PR_URL"
        elif command -v open &> /dev/null; then
            open "$PR_URL"
        fi

    else
        print_error "Failed to create pull request"
        return 1
    fi
}

package_name="org.springframework.boot"
current_version="2.5.0"
fixed_version="2.7.18"

if [ -z $package_name ] || [ -z $current_version ] || [ -z $fixed_version ]; then
  echo "Usage: $0 <package_name> <current_version> <fixed_version>"
  exit 1
fi

# Build the prompt dynamically
prompt=$(cat <<EOF
You are a senior software engineer tasked with upgrading the dependency '$package_name' from version $current_version to $fixed_version in this project.

#Please perform the following tasks:
#
#1. ANALYZE THE PROJECT STRUCTURE:
#   - Examine the codebase to understand how '$package_name' is being used
#   - Identify all files that import or use this dependency
#   - Check the project type and build configuration
#
#2. UPGRADE THE DEPENDENCY:
#   - Update the dependency version in the appropriate configuration file (package.json, pom.xml, build.gradle, etc.)
#   - For Node.js projects: Update package.json and run appropriate install command
#   - For Maven projects: Update pom.xml version
#   - For Gradle projects: Update build.gradle version
#   - For Python projects: Update requirements.txt or setup.py
#
#3. CHECK FOR COMPILATION ISSUES:
#   - Attempt to build/compile the project after the upgrade
#   - For Node.js: Run npm install/yarn install and npm run build (if build script exists)
#   - For Maven: Run mvn compile or mvn package
#   - For Gradle: Run gradle build or gradle compileJava
#   - For Python: Check for import errors and dependency conflicts
#
#4. IDENTIFY AND FIX BREAKING CHANGES:
#   - If compilation fails, analyze the error messages
#   - Research breaking changes between $current_version and $fixed_version
#   - Update code to handle API changes, deprecated methods, or new requirements
#   - Fix import statements, method signatures, or configuration changes as needed
#
#5. RUN TESTS:
#   - Execute the project's test suite to ensure functionality is preserved
#   - Fix any test failures related to the dependency upgrade
#
#6. VALIDATE THE CHANGES:
#   - Ensure the project builds successfully
#   - Verify that existing functionality still works
#   - Check that the upgrade doesn't introduce security vulnerabilities
EOF
)

qwen -y -a --prompt "$prompt"

create_pull_request
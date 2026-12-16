#!/bin/bash

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [[ "${CURRENT_BRANCH}" != "main" && "${CURRENT_BRANCH}" != "master" ]]; then
  echo "This command is not allowed to run in a current branch that is not main or master"
  exit 1
fi

echo ">>>> check pr list to request changes"
if [[ $(gh pr list -B ${CURRENT_BRANCH}) ]]; then
  echo "PR open listed. Notify to update"
  gh pr list -B ${CURRENT_BRANCH} | awk '{print$1}' | while read -r line; do
    if [ "$(gh pr view $line --json author --jq '.author.login')" != "dft-deploy" ]; then
      gh pr review $line --request-changes --body "The HEAD branch was updated!!! \
        I'll merge the updates into your branch, so make sure you test and/or resolve conflicts. \
        I'm requesting a review at this very moment, and I'll approve when this branch first deploy \
        into staging!"
    fi
  done
else
  echo "Noting to do, No PR found, done!"
fi

echo ">>>> force updating branches"
# The CircleCI checkout does not always bring every remote branch (the blobless clone
# sometimes has only the current branch), so fetch release/hotfix refs explicitly
# instead of relying on whatever the checkout left in `git branch -a`.
git fetch --no-tags origin \
  "+refs/heads/release/*:refs/remotes/origin/release/*" \
  "+refs/heads/hotfix/*:refs/remotes/origin/hotfix/*"

# lstrip=3 turns refs/remotes/origin/release/foo into release/foo
BRANCHES=$(git for-each-ref --format='%(refname:lstrip=3)' refs/remotes/origin/release refs/remotes/origin/hotfix)
if [[ -z "${BRANCHES}" ]]; then
  echo "No release and hotfix to update!"
  exit 0
fi

FAILED_BRANCHES=()
while read -r line; do
  echo ">>>CURRENT-LINE: ${line}"
  git checkout -B "${line}" "origin/${line}"
  if git merge -X theirs --no-edit "origin/${CURRENT_BRANCH}"; then
    git push --force origin "HEAD:refs/heads/${line}"
  else
    echo "Merge of origin/${CURRENT_BRANCH} into ${line} failed, skipping"
    git merge --abort || git reset --hard "origin/${line}"
    FAILED_BRANCHES+=("${line}")
  fi
done <<< "${BRANCHES}"

if [[ ${#FAILED_BRANCHES[@]} -gt 0 ]]; then
  echo "Could not update these branches (resolve the conflicts manually):"
  printf '  - %s\n' "${FAILED_BRANCHES[@]}"
  exit 1
fi

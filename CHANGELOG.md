# orb-standard-pipeline

## `[3.11.10 2026-12-16]`

### Changes

- **github-update** (`git-force-update`): Fixed the merge-back intermittently skipping every `release/*` and `hotfix/*` branch with `No release and hotfix to update!`. The CircleCI checkout (blobless clone) does not always bring the remote branches, so `git branch -a` sometimes listed only `main`. The script now fetches `refs/heads/release/*` and `refs/heads/hotfix/*` explicitly and lists them with `git for-each-ref`, without depending on the `origin/` or `remotes/origin/` prefix. Each branch is checked out from `origin/<branch>` and pushed with an explicit refspec. When a merge conflicts, the merge is aborted, the remaining branches are still updated, and the job fails at the end listing the branches that need a manual merge. Before, the first conflict stopped the loop.

### Added

N/A

### Removed

N/A

___

## `[3.11.8 2026-11-17]`

### Changes

- **merge-manifest**: Fixed `manifest blob unknown: Images with digests [...] required for pushing image into repository [...] do not exist` error on `docker manifest push`. When the per-arch images (`-amd64`/`-arm64`) are published as an OCI index (e.g. Buildx provenance attestation enabled, which happens when `extra-build-args` is overridden without `--provenance=false`), `docker manifest create` referenced digests that do not exist in ECR. The script now uses `docker buildx imagetools create`, which supports both OCI indexes and plain manifests, creating the `${CIRCLE_SHA1:0:7}` and `latest` tags in a single call (architectures are read from the images, so `annotate` is no longer needed). Added `set -eo pipefail` and a final `imagetools inspect` for troubleshooting.

### Added

N/A

### Removed

N/A

___

## `[3.11.7 2026-05-20]`

### Changes

- **merge-manifest**: The `latest` manifest index is now created from the same images as the SHA tag (`${CIRCLE_SHA1:0:7}-amd64` and `${CIRCLE_SHA1:0:7}-arm64`), removing the need to publish `latest-amd64` and `latest-arm64` suffixed images. The `build_tag` parameters in the multi-arch example have been updated accordingly.
- **ecr-build-and-push**: Added `--provenance=false` to `extra-build-args` to prevent Docker Buildx from generating a provenance attestation manifest, which was causing the multi-arch manifest merge to fail due to an unexpected extra manifest entry introduced by a Docker Buildx behavior change.

### Added

N/A

### Removed

N/A

___

## `[3.11.6 2025-06-11]`

### Changes

- **bearer**: Pinned Bearer scanner installation version (default `1.51.1`). Added new `bearer_version` parameter to the job, allowing version changes without publishing a new orb release.
- **merge-manifest**: Fixed `invalid reference format: repository name must be lowercase` error caused by `app_name` parameter receiving `${CIRCLE_PROJECT_REPONAME}` as a literal string instead of the resolved environment variable value. Added fallback and debug logs to the script.

### Added

N/A

### Removed

N/A

___

## `[3.11.5 2026-03-20]`

### Changes

N/A

### Added

- **New Azion CLI interface added**: Now you can use job `azion-purge` to invalidade edge caching

example:

```yaml
- dft/azion-purge:
    arguments: --urls=https://youcompany.com/static/content.ext
```

All available options on the original azion cli interface are availabe as follow:

```sh
Azion CLI 4.18.0

DESCRIPTION
  Deletes an object from the Cache or Tiered Cache layers before time-out

SYNOPSIS
  azion purge [flags]

EXAMPLES
  $ azion purge --wildcard "www.example.com/*"
  $ azion purge --urls "www.example.com,www.pudim.com"
  $ azion purge --cache-key "www.domain.com/@@cookie_name=cookie_value,www.domain.com/test.js"

LOCAL OPTIONS
      --cache-key string   Provides a list of URLs that must be purged from Azion Cache
  -h, --help               Displays more information about the purge command
      --layer string       Specifies the layer the purge will be executed. Possible values: 'cache' or 'tiered_cache' (default "edge_caching")
      --urls string        Provides a list of URLs that must be purged from Azion Cache
      --wildcard string    Specifies the Wildcard URL or Cache Key for the objects you want to purge. Only one Wildcard expression can be used per request.

GLOBAL OPTIONS
  -c, --config string      Sets the Azion configuration folder for the current command only, without changing persistent settings.
  -d, --debug              Displays log at a debug level
      --format string      Changes the output format passing the json value to the flag
  -l, --log-level string   Set the logging level, "debug", "info", or "error". (default "info")
      --no-color           Changes the output format passing the json value to the flag
      --out string         Exports the output to the given <file_path/file_name.ext>
  -s, --silent             Silences log completely; mostly used for automation purposes
      --timeout int        Defines how much time in seconds the CLI will wait before timing out from the HTTP connection (default 50)
  -t, --token string       Saves a given Personal Token locally to authorize CLI commands
  -y, --yes                Answers all yes/no interactions automatically with yes

LEARN MORE
  Use 'azion <command> <subcommand> --help' for more information about a command

```

### Removed

N\A

___


## `[3.11.4 2026-03-17]`

### Changes

- **deploy-to-s3**: Replaced `circleci/aws-s3` orb `sync` command with a direct `aws-cli/setup` + `aws s3 sync` invocation.
  - **Fix**: The upstream `aws-s3/sync` command wrapped the `arguments` parameter in quotes, causing multi-token arguments (e.g., `--endpoint-url <url>`) to be passed as a single string to the AWS CLI, resulting in `ParamValidation: Unknown options` errors.
  - **Improvement**: Custom credentials (`aws-access-key-id`, `aws-secret-access-key`) are now properly forwarded through `aws-cli/setup`, enabling S3-compatible storage providers (e.g., Azion Edge Storage) to work correctly.

  This refactor enables uploading artifacts to Azion Edge Storage (or any S3-compatible provider) by allowing custom credentials and endpoint configuration through the `arguments` parameter. Usage example:

  ```yaml
  - dft/deploy-to-s3:
      context: [DEFAULT, QA]
      aws-access-key-id: AZION_S3_ACCESS_KEY
      aws-secret-access-key: AZION_S3_SECRET_KEY
      arguments: --profile default --endpoint-url $AZION_S3_ENDPOINT
      bucket: s3://bob-br-qa-data-storage/temporary_files/
      use_docker_build: false
      folder: app1
  ```

### Added

N\A

### Removed

N\A



## `[3.11.3 2025-12-07]`

### Changes

- Added the `app_name` parameter to the `merge-manifest` job, allowing users to specify the application name when creating the manifest.

### Added

N\A

### Removed

N\A

___

## `[3.11.2 2025-12-05]`

### Changes

- Job `sonarqube` now has a new parameter `checkout_method` to configure checkout step to always clone project with full history to prevent issues in SonarQube scan. The error log this new version fixes is:
  
  ```log
  12:58:40.047 ERROR Error during SonarScanner CLI execution
  java.lang.IllegalStateException: java.util.concurrent.ExecutionException: java.lang.IllegalStateException: org.eclipse.jgit.errors.MissingObjectException: Missing blob 4f0065563787d0bd03490ba7d3ae00059bd3d40a
  ```

### Added

N\A

### Removed

N\A

___


## `[3.11.1 2025-07-25]`

Change as appropriate to build multi-arch.

### Changes

- Example to multi-arch with 2 builds and 1 manifest index

### Added

- `merge-manifest` created to create a index in ECR to both architecture `arm64` and `amd64`

### Removed

N/A

___

## `[3.11.0 2025-06-24]`

Include new architecture to deploy, build option `arm64`.

### Changes

- `ecr-build-and-push` update version and include new parameters to setup `platform` and run `config_docker` into this step
- `orb dependency` update `circleci/aws-ecr@7.3.0` to `circleci/aws-ecr@8.2.1`
- Enabled mult-arch build by default
- Update Sonarqube image version to `latest`
- `sam-deploy` update dependency orb  `circleci/aws-sam-serverless` from `3.0` to `3.3.0` to include job parameter `sam_cli_version` to arbitrary change SAM CLI version to install to void further problems with new cli versions, as in this [ISSUE](https://github.com/aws/aws-sam-cli/issues/8141) where `v1.142.0` crashes our pipeline. The default value still `latest` but it's possible to use like the example below:

    ```yaml
    version: 2.1
    orbs:
      dft: dafiti-group/orb-standard-pipeline@3.11.0
    workflows:
      example:
        jobs:
          - dft/sam-deploy:
              sam_cli_version: v.1.141.0
    ```

### Added

N\A

### Removed

Remove delivery to `CL` in example to deploy multi-country

___

## `[3.10.0 2025-03-18]`

Pipelinei context for lambdas using  `sam-deploy` has changes !

Now the `sam-deploy` has parameter `use_container` to switch between `true/false` value and change `sam build` command behavior.

Deprecated jobs using Gitlab integrations removed

### Changes

- `sam-deploy` job has changes to fit new deployment standard
- `config_git` command remove setup for gitlab

### Added

N\A

### Removed

- Commands:
  - `clone_ncharts` deprecated command removed
- Jobs:
  - `eks-deploy-gitlab` deprecated Job removed
  - `eks-promote-gitlab` deprecated Job removed
- Scripts:
  - `config-git.sh` removed configuration for GITLAB
  - `gitlab-update` deprecated script removed

___

## `[3.9.0 2025-03-06]`

### Changes

N/A

### Added

- New job to auto approve PRs.

### Removed

N/A

___


## `[3.8.0 2025-02-11]`

### Changes

N/A

### Added

- Add a job bearer for a SAST scan that comments on the PR with a description and resolution of the vulnerability.

### Removed

- Remove example to `deploy-latam.yaml` with jobs that delivery in GITLAB.

___


## `[3.7.0 2024-10-29]`

### Changes

- `eks-deploy` job change argument `country` now using the environment `COUNTRY`.
- `eks-promote` job change argument `country` now using the environment `COUNTRY`.

### Added

- `examples` of pipeline using `gitops` to deploy multi-country

### Removed

N\A

___


## `[3.6.0 2024-08-23]`

### Changes

- `unit-test` job include a extra argument `services` to include more items to be build on unit-testing context. The arg type is a `string` and should separate with `spaces`. Ex:

    ```yaml
    version: 2.1
    workflows:
      deployment-flow:
        jobs:
          - dft/unit-test:
              name: unit-test
              services: "flyway_test mysql_test"
    ```

### Added

N\A

### Removed

N\A

___


## `[3.5.0 2024-06-10]`

### Changes

- Changed `unit-test` job to set custom executor (runner)
- Changed `sam-deploy` job to set custom executor (runner)
- Changed `deploy-to-s3` job to set custom executor (runner)
- Changed `deploy-to-s3` job to include two new parameters so that it is possible to set up and deploy S3 artifacts without Docker build

### Added

- Include new `executor` type `machine` to execute jobs in machines
- Include `arguments` parameter in `deploy-to-s3` job

### Removed

N\A

___

## `[3.4.0 2024-02-19]`

### Changes

- Changed default repo from argo to gitops in `commands/clone_gitops.yaml`.
- Included gitlab's git configuration in scripts `config_git`.
- Include `git pull --rebase` in promote jobs to prevent conflicts on `push`

### Added

- Added job `eks-deploy-gitlab`. It just change the image tag in `ncharts` repository on gitlab.
- Added job `eks-promote-gitlab`. It promotes the tag in preprod to prod file.
- Added commands `clone_ncharts` to download the gilab ncharts repo.
- Added Country in `grafana-notify` script.

### Removed

N\A

___


## `[3.3.0 2024-01-18]`

### Changes

- Changed the command `config_docker` version `src/commands/config_docker.yml`
- Changed the version `docker_version` to setup build in job `ecr-build-and-push`

### Added

- Added variables `path` and `no_output_timeout` in job `ecr-build-and-push`

### Removed

N\A

___


## `[3.2.0 2023-11-08]`

### Changes

- New executor `arn` to be used in `ecr-build-and-push`
- Update `job ecr-build-and-push` including a new parameter `docker_version` to setup custom docker versions
- Update command `config_docker`  including a new parameter `version` to setup docker context

### Added

N\A

### Removed

N\A

___


## `[3.1.2 2023-07-24]`

### Changes

- dft/eks-deploy fix the action for rollback, stop validating if the hash existis in github and validate if the aws ecr has the desired image hash

### Added

N\A

### Removed

N\A

___

## `[3.1.1 2023-07-12]`

### Changes

Fix jobs:

- `eks-deploy`
- `eks-promote`

Booth of then now has a flag `use_yq` with default value `true` that change the behavior of the action to change image tag in deployment file.

The default image `cimg/base:stable` has the binary `yq` <https://mikefarah.gitbook.io/yq/> already installed that make ease to change values in yaml file like a pro.

This feature will only work when de deployment file is a `kustomization.yaml` file that has the yaml structure like:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: example
helmCharts:
  - name: my-helm
    version: 0.0.1
    repo: https://my-repo.io
    valuesInline:
      image:
        tag: "767ccdc" 
```

Then the command:

```sh
yq -i '.helmCharts[0].valuesInline.image.tag = "[new value]"'
```


### Added

N\A

### Removed

N\A

___


## `[3.1.0 2023-07-04]`

### Changes

Included `sonarqube` **COVERAGES**

[More info at Confluence page](https://dafiti.jira.com/wiki/spaces/PLAT/pages/3778314987/Cobertura+de+testes)

- The docker image of `sonarqube` executor changed from: `newtmitch/sonar-scanner:4` to: `sonarsource/sonar-scanner-cli:4`
- job `unit-test` include new parameters:
  - **`has_coverage`**: `boolean` to flag project that has coverage, default `false`
  - **`coverage_file`** The name of the coverage file generated in test, default ""
  - **`container_work_dir`** The base path inside container, default "/app/"
- job `sonarqube` include new parameters:
  - **`has_coverage`**: `boolean` to flag project that has coverage, default `false`

### Migrating to this version and using sonar coverage

- Requirements:
  - Your project must generate a valid file source to be uploaded to `Sonarqube` in the san
    - Some examples:

      ```sh
      # golang ======
      go test -coverprofile=profile.cov ./... 
      # will generate a file [profile.cov]
      
      # php ======
      XDEBUG_MODE=coverage phpunit --coverage-clover clover.xml --testdox --color 
      # will generate a file [clover.xml]
      
      # nodejs =====
      # you must config your jest correctly before executing the command below!
      jest --collect-coverage
      # the command above will produce a file [lcov.info]
      ```

      >Remember to add the coverage file to .gitignore file!
  - Your project `MUST HAVE` a file in the root called `sonar-project.properties` as the example below:

    ```ini
    # find the right [STACK_KEY_PROPERTY] at https://docs.sonarqube.org/10.0/analyzing-source-code/test-coverage/test-coverage-parameters/
    # some examples of [STACK_KEY_PROPERTY]:
    #   sonar.go.coverage.reportPaths
    #   sonar.coverage.jacoco.xmlReportPaths
    #   sonar.jacoco.reportPaths
    #   sonar.javascript.lcov.reportPaths
    #   sonar.php.coverage.reportPaths
    #   sonar.python.coverage.reportPaths
    [STACK_KEY_PROPERTY]= # place here the generate file
    sonar.coverage.exclusions= # place here the exclusions
    sonar.test.inclusions= # place here tye inclusions
    sonar.qualitygate.wait=true
    ```

- Pipeline adjustment:

    ```yaml
    #...
    orbs:
      dft: dafiti-group/orb-standard-pipeline@3.1.0 # or greater
    #...
    workflows:
      #...
      deployment-flow:
        #...
        - dft/unit-test:
            name: unit-test
            #...
            has_coverage: true
            coverage_file: profile.cov # from go example
            container_work_dir: /app/ # where inside container the generated file is placed to be copied to workplace
        - dft/sonarqube:
            name: sonarqube
            #...
            has_coverage: true
            requires: ['unit-test']
      #...
    ```

___

## `[3.0.3 2023-06-30]`

### Changes

- fix block PR function, now just block PR that destiny is HEAD Branch

### Added

N\A

### Removed

N\A
## `[3.0.2 2023-04-25]`

### Changes

- updated `dft/sam-deploy` to use `machine` instead of `docker` engine

### Added

N\A

### Removed

N\A

___

## `[3.0.1 2023-04-04]`

### Changes

- update `github-update` job to fix the `regex` to loop only branchs that starts with `release` or `hotfix`
- fix the issue #22 include `--on-failure DELETE` in the `sam-deploy` job.
- fix the issue #20 include a parameter `path` to job `invalidate-cache` with default value `/*`

### Added

N\A

### Removed

N\A

___

## `[3.0.0] - 2023-03-28`

### Changes

- changed the `eks-deploy` to target default repository `gitops`

  ```yaml
  - dft/eks-deploy:
      name: deploy-to-(live|qa)
      context: [DEFAULT, (LIVE|QA)]
  ```

  There are no need to pass the parameters `deployment_path` or even `gitops` to target the `gitops` repository.
  The default values of this job and the environments `LIVE QA DEFAULT` has the values needed to perform the deploy using only the context.
- updated `eks-promote` to target default repository `gitops`.

  ```yaml
  - dft/eks-promote:
      name: promote-to-live
      context: [DEFAULT]
  ```

  The `eks-promote` job will automatically get the `image.tag` from `gitops/apps/${COUNTRY}/${CIRCLE_PROJECT_REPONAME}/qa/kustomization.yaml` to replace in `gitops/apps/${COUNTRY}/${CIRCLE_PROJECT_REPONAME}/live/kustomization.yaml`. There are more variables to handle this job like:
  | parameter     | type     | description                                                |
  | :------------ | :------- | :--------------------------------------------------------- |
  | `app_name`    | `string` | Default is env `$CIRCLE_PROJECT_REPONAME`                  |
  | `origin_env`  | `string` | Default is `qa`, the folder name where to get `image.tag`  |
  | `destiny_env` | `string` | Default `live`, the folder name where to place `image.tag` |
  | `origin`      | `string` | Override all path creation to get the `image.tag` from     |
  | `destiny`     | `string` | Override all path creation to place the `image.tag`        |
- Changes `instana-notify` job, the parameter `service_name` to default `${CIRCLE_PROJECT_REPONAME}.${COUNTRY}.${ENV_SHORT}`

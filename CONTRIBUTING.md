# Contributing

When contributing to this repository, please first discuss the change you wish to make via issue,
email, or any other method with the owners of this repository before making a change. 

Please note we have a code of conduct, please follow it in all your interactions with the project.

## Testing

Run `swift test` for macOS. In Xcode, select the SketchKit package scheme and run
the tests on an iPhone or Apple TV simulator for iOS or tvOS coverage.

The keyboard isolation test needs two live window scenes. Generate its iPad host
from the repository root using the Tuist version pinned in `mise.toml`.

```sh
mise install tuist
mise exec -- tuist generate --path IntegrationTests --no-open
```

Open `IntegrationTests/SceneHost.xcworkspace`, select the `SceneHost` scheme and
run the tests on an iPad simulator with iPadOS 17 or later. The test opens a
second scene, checks the cached keyboard height in each scene and requests
destruction of the extra session when it finishes.

## Pull Request Process

1. Ensure any install or build dependencies are removed before the end of the layer when doing a 
   build.
2. Update the README.md with details of changes to the interface, this includes new environment 
   variables, exposed ports, useful file locations and container parameters.
3. Increase the version numbers in any examples files and the README.md to the new version that this
   Pull Request would represent. The versioning scheme we use is [SemVer](http://semver.org/).
4. You may merge the Pull Request in once you have the sign-off of two other developers, or if you 
   do not have permission to do that, you may request the second reviewer to merge it for you.

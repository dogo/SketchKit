# Warn if PR is a Work in Progress and shouldn't be merged yet
warn("PR is classed as Work in Progress") if defined?(github) && github.pr_title.include?("WIP")

# Warn if the PR is considered "big" (more than 150 lines of code changed)
warn("Big PR - #{git.lines_of_code} lines of code") if git.lines_of_code > 150

# Ensure testing shortcuts (fdescribe, fit) aren't accidentally merged into master
fail("fdescribe found in tests") if `grep -r fdescribe Tests/ `.length > 1
fail("fit found in tests") if `grep -r fit Tests/ `.length > 1

swift_files = (git.added_files + git.modified_files - git.deleted_files).grep(%r{\A(Sources|Tests)/.*\.swift\z})
unless swift_files.empty?
  # Use the project version instead of the binary bundled with danger-swiftlint.
  swiftlint.binary_path = `mise which swiftlint`.strip
  swiftlint.lint_files(swift_files, fail_on_error: true, additional_swiftlint_args: '--no-cache')
end

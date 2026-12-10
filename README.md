# PowerShell Style Guide

A comprehensive style guide for writing consistent, maintainable, and professional PowerShell code. Designed for use by both human developers and AI agents (LLMs).

## About

Use this guide to apply the same coding conventions in hand-written and AI-generated code.

## Documentation

The complete style guide is available in [STYLE_GUIDE.md](STYLE_GUIDE.md). Extended rationale, design philosophy, and historical context are documented in the companion [STYLE_GUIDE_RATIONALE.md](STYLE_GUIDE_RATIONALE.md). For a concise picture of the skills expected of a typical human reader, see the [reader skill profile](docs/reader-skill-profile.md).

### Generated Versions

For convenience, this repository provides four generated versions of the style guide:

- **[copilot-instructions.md](copilot-instructions.md)** — Repository-wide instructions for GitHub Copilot. Use this file if the guide's conventions apply to all code in your project. Copy it to `.github/copilot-instructions.md` in your project.

- **[powershell.instructions.md](powershell.instructions.md)** — File-specific instructions for GitHub Copilot in a mixed-language project. Copy it to `.github/instructions/powershell.instructions.md` in your project. Its YAML front matter sets `applyTo: "**/*.ps1"` to match only `.ps1` files at any directory depth.

- **[STYLE_GUIDE_CHAT.md](STYLE_GUIDE_CHAT.md)** — Formatted for copy-pasting into interactive chat sessions with LLMs (ChatGPT, Claude, etc.). The content is wrapped in a markdown code fence for easy sharing.

- **[STYLE_GUIDE_FULL.md](STYLE_GUIDE_FULL.md)** — A merged version combining the actionable rules from [STYLE_GUIDE.md](STYLE_GUIDE.md) with the design rationale from [STYLE_GUIDE_RATIONALE.md](STYLE_GUIDE_RATIONALE.md). This is the comprehensive version intended for human readers who want both the rules and the reasoning behind them in a single document.

These files are generated from [STYLE_GUIDE.md](STYLE_GUIDE.md) and [STYLE_GUIDE_RATIONALE.md](STYLE_GUIDE_RATIONALE.md). When you change either source, [regenerate the artifacts and commit them in the same pull request](CONTRIBUTING.md#regenerate-and-publish-the-style-guide-artifacts). The [build workflow](.github/workflows/build.yml) rejects generated files that do not match their sources. After that check passes, a separate read-only job uploads the four committed files from the triggering revision without running the generator. CI does not commit changes to the repository.

Pull-request artifacts are previews from the pull request's merge revision, not proof of completed review. Artifacts from a push to `main` contain that run's landed committed files; use the run's repository, event, and commit identity together with the applicable pull-request review and merge record to identify accepted output. Upload success alone does not prove review or merge acceptance.

### Table of Contents

The [STYLE_GUIDE.md](STYLE_GUIDE.md) document contains the following sections:

1. [Code Layout and Formatting](STYLE_GUIDE.md#code-layout-and-formatting)
2. [Capitalization and Naming Conventions](STYLE_GUIDE.md#capitalization-and-naming-conventions)
3. [Documentation and Comments](STYLE_GUIDE.md#documentation-and-comments)
4. [Functions and Parameter Blocks](STYLE_GUIDE.md#functions-and-parameter-blocks)
5. [Error Handling](STYLE_GUIDE.md#error-handling)
6. [Language Interop, Versioning, and .NET](STYLE_GUIDE.md#language-interop-versioning-and-net)
7. [Output Formatting and Streams](STYLE_GUIDE.md#output-formatting-and-streams)
8. [Performance, Security, and Other](STYLE_GUIDE.md#performance-security-and-other)

## Goals

- **Consistency** helps you use the same coding patterns across projects.
- **Readability**: Make code easier to understand and maintain
- **Quality**: Promote best practices and professional standards
- **Accessibility**: Useful for both humans and AI/LLM code generation

## Contributing

This is a living document. Feedback and contributions are welcome to help improve and expand this guide.

## Acknowledgments

See [ACKNOWLEDGMENTS.md](ACKNOWLEDGMENTS.md) for the project credits and sources.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

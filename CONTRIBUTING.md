# Contributing Guidelines

Thank you for your interest in contributing!  
We welcome contributions of all kinds, including bug reports, feature requests, documentation improvements, and code changes.

---

## 🛠 How to Contribute

1. **Fork the repository**  
   Create your own fork and work from there.

2. **Create a branch**  
   Use a descriptive branch name:  

```bash
git checkout -b fix/issue-123
git checkout -b feature/add-login
```

3. **Make your changes**  
- Follow the coding style used in the project.  
- Keep commits clear and focused.  
- Add comments when needed.  

4. **Run the checks**  
This package is pure Dart with no runtime dependencies. Before submitting, run:

```bash
dart pub get
dart format lib test tool
dart analyze --fatal-warnings
dart test
```

Live API tests are opt-in and require a `.env` file (see `.env.example`):

```bash
RUN_INTEGRATION=true dart test test/integration
```

Add unit tests under `test/unit/` for every new behavior. Do not make CI depend on
real WhatsApp credentials.

5. **Submit a pull request (PR)**  
- Describe the problem and solution.  
- Link to any related issue(s).  
- Be open to feedback and discussion.

---

## 📖 Reporting Issues

- Use the issue tracker for bugs, feature requests, and questions.  
- When reporting a bug, include steps to reproduce it and expected behavior.  
- Add screenshots or logs if it helps explain the issue.  

---

## ✅ Code Style

- Run `dart format` before committing.
- Write meaningful commit messages.
- Keep functions small and focused.
- Keep the package dependency-free at runtime; platform code belongs behind conditional
  imports in `lib/src/utils/http/`.
- Keep `README.md`, `CHANGELOG.md`, `GEMINI.md` and the docs site in sync with API changes.  

---

## 🤝 Community Rules

- Be respectful and kind.  
- Assume good intentions.  
- Help make this a welcoming space for everyone.  

---

## 📜 License

By contributing, you agree that your contributions will be licensed under the same license as this project.
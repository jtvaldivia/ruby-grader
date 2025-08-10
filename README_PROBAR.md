# Try the new features of ruby_test_student_grader

This document helps you quickly try the new features: CSV/PDF export, code similarity, class (multi-student) reports, and course name in the HTML report.

Requirements:

- Ruby >= 3.2
- Bundler
- (Optional) PDF: `prawn` gem

## 1) Start the gem console

```bash
bin/console
```

Inside the console, you can run the examples below. If you prefer, copy the snippets into a `.rb` script and run with `bundle exec ruby your_script.rb`.

## 2) Single report (HTML/CSV)

```ruby
require "ruby_test_student_grader"

reporter = RubyTestStudentGrader::Reporter.new(
  5.2,                 # total_score
  6.0,                 # max_score
  ["test_model"],      # failed_tests
  "Good job",          # feedback
  course_name: "IIC2143"
)

reporter.generate # => test_report.html by default (or the path you pass)
reporter.generate_csv("public/test_report.csv")
```

By default, the HTML uses the course name passed via `course_name` or, if omitted, the `COURSE_NAME` environment variable.

## 3) PDF (optional)

Install `prawn` if you don't have it:

```bash
bundle add prawn
```

Then in Ruby:

```ruby
reporter.generate_pdf("public/test_report.pdf") # generates a PDF if prawn is installed
```

If `prawn` isn't available, the call will show a warning and return `nil`.

## 4) Class reports (index + per-student files)

```ruby
students = [
  { id: 1, name: "Alice", total_score: 5.2, max_score: 6.0, failed_tests: ["test_model"],      feedback: "Good job" },
  { id: 2, name: "Bob",   total_score: 3.9, max_score: 6.0, failed_tests: ["test_controller"], feedback: "Check controllers" }
]

RubyTestStudentGrader::ClassReporter
  .new(students, course_name: "IIC2143", output_dir: "public/reports")
  .generate_all
# Creates public/reports/index.html and one .html and .csv per student
```

## 5) Basic code similarity (Jaccard)

```ruby
code_a = "def sum(a,b); a+b; end"
code_b = "def add(x,y); x + y; end"

RubyTestStudentGrader::Similarity.jaccard(code_a, code_b, k: 5)
# => 0.0..1.0 (higher means more similar)
```

## 6) Environment variables

You can set the course via an environment variable to avoid passing `course_name` each time:

```bash
export COURSE_NAME="IIC2143"
```

## 7) Output locations

- Default HTML: `test_report.html` (or the path you give)
- Default CSV: `test_report.csv` (or the path you give)
- Default PDF: `test_report.pdf` (if `prawn` is available)
- Class reports: `public/reports/` (configurable with `output_dir`)

## 8) Common issues

- PDF not generated: install `prawn` with `bundle add prawn`.
- Permissions/paths: create the `public/` or `public/reports/` directory if it doesn't exist.
- 0% score: ensure `max_score` is > 0.

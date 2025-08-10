#!/usr/bin/env ruby
# frozen_string_literal: true

# Demo script to verify the gem features still work.
# Generates HTML, CSV, optional PDF, class reports, and prints a similarity score.

require "bundler/setup"
require "fileutils"
require "ruby_test_student_grader"

OUTPUT_DIR = File.expand_path("../public", __dir__)
CLASS_DIR = File.join(OUTPUT_DIR, "reports")

FileUtils.mkdir_p OUTPUT_DIR
FileUtils.mkdir_p CLASS_DIR

puts "Using output directory: #{OUTPUT_DIR}"

# 1) Single report (HTML + CSV)
reporter = RubyTestStudentGrader::Reporter.new(
  5.2,                 # total_score
  6.0,                 # max_score
  ["test_model"],      # failed_tests
  "Good job",          # feedback
  course_name: ENV["COURSE_NAME"] || "IIC2143"
)

html_path = File.join(OUTPUT_DIR, "test_report.html")
csv_path  = File.join(OUTPUT_DIR, "test_report.csv")

reporter.generate_html(html_path)
reporter.generate_csv(csv_path)

puts "Generated HTML: #{html_path}"
puts "Generated CSV:  #{csv_path}"

# 2) Optional PDF
pdf_path = File.join(OUTPUT_DIR, "test_report.pdf")
pdf_result = reporter.generate_pdf(pdf_path)
if pdf_result
  puts "Generated PDF:  #{pdf_path}"
else
  puts "PDF not generated (prawn not installed) — optional step."
end

# 3) Class reports
students = [
  { id: 1, name: "Alice", total_score: 5.2, max_score: 6.0, failed_tests: ["test_model"],      feedback: "Good job" },
  { id: 2, name: "Bob",   total_score: 3.9, max_score: 6.0, failed_tests: ["test_controller"], feedback: "Check controllers" }
]

index_path = RubyTestStudentGrader::ClassReporter.new(
  students,
  course_name: ENV["COURSE_NAME"] || "IIC2143",
  output_dir: CLASS_DIR
).generate_all

puts "Generated class index: #{index_path}"

# 4) Similarity demo
code_a = "def sum(a,b); a+b; end"
code_b = "def add(x,y); x + y; end"
score = RubyTestStudentGrader::Similarity.jaccard(code_a, code_b, k: 5)
puts "Similarity score (Jaccard k=5): #{score}"

puts "\nAll done. Open the generated files to verify the output."

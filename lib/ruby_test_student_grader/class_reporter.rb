# frozen_string_literal: true

module RubyTestStudentGrader
  # Genera reportes para múltiples estudiantes y un índice HTML simple.
  class ClassReporter
    # students: Array<Hash> con claves:
    #   :id, :name, :total_score, :max_score, :failed_tests (Array), :feedback (String)
    # opts: { course_name?: String, output_dir?: String }
    def initialize(students, **opts)
      @students = students
      @course_name = opts[:course_name] || ENV["COURSE_NAME"] || "Curso"
      @output_dir = opts[:output_dir] || "reports"
    end

    def generate_all
      Dir.mkdir(@output_dir) unless Dir.exist?(@output_dir)

      index_rows = []
      @students.each do |s|
        base = safe_slug("#{s[:id]}-#{s[:name]}")
        html_path = File.join(@output_dir, "#{base}.html")
        csv_path = File.join(@output_dir, "#{base}.csv")

        reporter = Reporter.new(
          s[:total_score],
          s[:max_score],
          s[:failed_tests] || [],
          s[:feedback].to_s,
          course_name: @course_name
        )
        reporter.generate_html(html_path)
        reporter.generate_csv(csv_path)

        percentage = s[:max_score].to_f.zero? ? 0.0 : (s[:total_score].to_f / s[:max_score] * 100)
        index_rows << {
          id: s[:id], name: s[:name], html: File.basename(html_path), csv: File.basename(csv_path), percentage: percentage.round(2)
        }
      end

      index_file = File.join(@output_dir, "index.html")
      File.write(index_file, render_index(index_rows))
  puts "✅ Class index generated at: #{index_file}"
      index_file
    end

    private

    def safe_slug(str)
      str.to_s.downcase.gsub(/[^a-z0-9\-]+/, "-").gsub(/-+/, "-").gsub(/^-|-$|\A\z/, "")
    end

    def render_index(rows)
      <<~HTML
        <!DOCTYPE html>
        <html>
          <head>
            <meta charset="utf-8" />
            <title>Reporte de Clase - #{@course_name}</title>
            <style>
              body { font-family: Arial, sans-serif; margin: 2rem; }
              table { border-collapse: collapse; width: 100%; }
              th, td { border: 1px solid #ddd; padding: 8px; }
              th { background: #f4f4f4; }
            </style>
          </head>
          <body>
            <h1>Reporte de Clase - #{@course_name}</h1>
            <table>
              <thead>
                <tr>
                  <th>ID</th>
                  <th>Nombre</th>
                  <th>Porcentaje</th>
                  <th>HTML</th>
                  <th>CSV</th>
                </tr>
              </thead>
              <tbody>
                #{rows.map { |r| "<tr><td>#{r[:id]}</td><td>#{r[:name]}</td><td>#{r[:percentage]}%</td><td><a href=\"#{r[:html]}\">Ver</a></td><td><a href=\"#{r[:csv]}\">Descargar</a></td></tr>" }.join}
              </tbody>
            </table>
          </body>
        </html>
      HTML
    end
  end
end

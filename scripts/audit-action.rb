require_relative '../lib/git_audit'

begin
  limit = Integer(ENV.fetch('AUDIT_LIMIT'), 10)
  report = GitAudit.audit(ENV.fetch('GITHUB_WORKSPACE'), limit: limit)
  outputs = {
    'inspected' => report.fetch(:inspected),
    'collaborative-commits' => report.fetch(:collaborativeCommits),
    'malformed-trailers' => report.fetch(:malformedTrailers)
  }

  File.open(ENV.fetch('GITHUB_OUTPUT'), 'a') do |file|
    outputs.each { |name, count| file.puts("#{name}=#{count}") }
  end
  puts "Inspected #{outputs['inspected']} commits."
  puts "Collaborative commits: #{outputs['collaborative-commits']}."
  puts "Malformed trailers: #{outputs['malformed-trailers']}."
rescue ArgumentError, Timeout::Error
  warn 'Could not audit the checkout. Check that it contains Git history and that limit is an integer from 1 to 10000.'
  exit 2
end

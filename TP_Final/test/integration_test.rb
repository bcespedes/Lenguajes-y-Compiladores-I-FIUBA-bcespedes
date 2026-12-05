require 'minitest/autorun'
require 'open3'

class IntegrationTest < Minitest::Test
  FIXTURE_DIR = File.expand_path('../integration-test', __dir__)
  MAIN_RB = File.expand_path('../main.rb', __dir__)

  Dir.glob("#{FIXTURE_DIR}/*.lox").each do |lox_file|
    expected_file = lox_file.sub(/\.lox$/, '.expected')
    next unless File.exist?(expected_file)

    test_name = File.basename(lox_file, '.lox').tr('-', '_')
    define_method("test_#{test_name}") do
      expected = File.read(expected_file).chomp
      stdout, _stderr, status = Open3.capture3('ruby', MAIN_RB, stdin_data: File.read(lox_file))

      assert_predicate status, :success?, 'Interpreter exited with error'
      assert_equal expected, stdout.chomp
    end
  end
end

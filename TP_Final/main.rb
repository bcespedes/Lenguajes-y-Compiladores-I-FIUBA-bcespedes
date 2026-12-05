require_relative 'r-lox/scanner'
require_relative 'r-lox/parser'
require_relative 'r-lox/interpreter'
require_relative 'r-lox/debugger'
require_relative 'r-lox/errors'

def run(source, debug: false)
  tokens = Scanner.new(source).scan
  statements = Parser.new(tokens).parse
  interpreter = debug ? Debugger.new(source) : Interpreter.new
  interpreter.interpret(statements)
rescue LoxError => e
  warn "[error] #{e.message}"
  exit(1)
end

def main
  debug = !ARGV.delete('--debug').nil?
  if ARGV[0]
    run(File.read(ARGV[0]), debug: debug)
  elsif $stdin.tty?
    while (line = $stdin.gets)
      run(line, debug: debug)
    end
  else
    run($stdin.read, debug: debug)
  end
end

main

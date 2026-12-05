# rubocop:disable Style/OneClassPerFile
class LoxError < StandardError
  attr_reader :line

  def initialize(message, line: nil)
    @line = line
    super(line ? "[line #{line}] #{message}" : message)
  end
end

class LoxLexicalError < LoxError; end
class LoxSyntaxError < LoxError; end
class LoxRuntimeError < LoxError; end
class LoxResolveError < LoxError; end
# rubocop:enable Style/OneClassPerFile

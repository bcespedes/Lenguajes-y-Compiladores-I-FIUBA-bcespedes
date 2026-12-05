# rubocop:disable Style/OneClassPerFile
class ReturnValue < StandardError
  attr_reader :value

  def initialize(value)
    super('return')
    @value = value
  end
end

class LoxFunction
  attr_reader :arity, :declaration

  def initialize(declaration, closure_environment)
    @declaration = declaration
    @closure_environment = closure_environment
    @arity = declaration.parameters.length
  end

  def call(interpreter, arguments)
    function_environment = Environment.new(enclosing: @closure_environment)
    @declaration.parameters.zip(arguments).each do |parameter, argument|
      function_environment.define(parameter.lexeme, argument)
    end

    interpreter.execute_block(@declaration.body, function_environment)
    nil
  rescue ReturnValue => e
    e.value
  end
end
# rubocop:enable Style/OneClassPerFile

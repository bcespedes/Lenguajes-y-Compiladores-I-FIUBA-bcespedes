# rubocop:disable Style/OneClassPerFile
class Statement
  def initialize(*); end
end

class ExpressionStatement < Statement
  attr_reader :expression, :line

  def initialize(expression, line = nil)
    super()
    @expression = expression
    @line = line
  end
end

class PrintStatement < Statement
  attr_reader :expression, :line

  def initialize(expression, line = nil)
    super()
    @expression = expression
    @line = line
  end
end

class BlockStatement < Statement
  attr_reader :statements, :line

  def initialize(statements, line = nil)
    super()
    @statements = statements
    @line = line
  end
end

class VariableDeclarationStatement < Statement
  attr_reader :name, :initializer, :line

  def initialize(name, initializer, line = nil)
    super()
    @name = name
    @initializer = initializer
    @line = line
  end
end

class FunctionDeclarationStatement < Statement
  attr_reader :name, :parameters, :body, :line

  def initialize(name, parameters, body, line = nil)
    super()
    @name = name
    @parameters = parameters
    @body = body
    @line = line
  end
end

class ReturnStatement < Statement
  attr_reader :value, :line

  def initialize(value, line = nil)
    super()
    @value = value
    @line = line
  end
end

class IfStatement < Statement
  attr_reader :condition, :then_branch, :else_branch, :line

  def initialize(condition, then_branch, else_branch, line = nil)
    super()
    @condition = condition
    @then_branch = then_branch
    @else_branch = else_branch
    @line = line
  end
end

class WhileStatement < Statement
  attr_reader :condition, :body, :line

  def initialize(condition, body, line = nil)
    super()
    @condition = condition
    @body = body
    @line = line
  end
end
# rubocop:enable Style/OneClassPerFile

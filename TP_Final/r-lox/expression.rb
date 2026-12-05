# rubocop:disable Style/OneClassPerFile
class Expression
  def initialize(*); end
end

class BinaryExpression < Expression
  attr_reader :left, :operator, :right

  def initialize(left, operator, right)
    super()
    @left = left
    @operator = operator
    @right = right
  end
end

class GroupingExpression < Expression
  attr_reader :expression

  def initialize(expression)
    super()
    @expression = expression
  end
end

class LiteralExpression < Expression
  attr_reader :value

  def initialize(value)
    super()
    @value = value
  end
end

class UnaryExpression < Expression
  attr_reader :operator, :right

  def initialize(operator, right)
    super()
    @operator = operator
    @right = right
  end
end

class CallExpression < Expression
  attr_reader :callee, :arguments

  def initialize(callee, arguments)
    super()
    @callee = callee
    @arguments = arguments
  end
end

class VariableExpression < Expression
  attr_reader :name

  def initialize(name)
    super()
    @name = name
  end
end

class AssignmentExpression < Expression
  attr_reader :name, :value

  def initialize(name, value)
    super()
    @name = name
    @value = value
  end
end

class LogicalExpression < Expression
  attr_reader :left, :operator, :right

  def initialize(left, operator, right)
    super()
    @left = left
    @operator = operator
    @right = right
  end
end

class TernaryExpression < Expression
  attr_reader :condition, :then_branch, :else_branch

  def initialize(condition, then_branch, else_branch)
    super()
    @condition = condition
    @then_branch = then_branch
    @else_branch = else_branch
  end
end
# rubocop:enable Style/OneClassPerFile

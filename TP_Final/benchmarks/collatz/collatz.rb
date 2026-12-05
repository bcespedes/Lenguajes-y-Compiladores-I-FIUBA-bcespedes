def collatz_steps(num)
  steps = 0
  while num != 1
    if num.even?
      num /= 2
    else
      num = (3 * num) + 1
    end
    steps += 1
  end
  steps
end

puts collatz_steps(1)
puts collatz_steps(2)
puts collatz_steps(3)
puts collatz_steps(6)
puts collatz_steps(27)

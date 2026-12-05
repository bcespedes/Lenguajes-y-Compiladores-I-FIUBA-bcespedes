def print_collatz_sequence(num)
  puts num
  while num != 1
    if num.even?
      num /= 2
    else
      num = (3 * num) + 1
    end
    puts num
  end
end

print_collatz_sequence(6)

require 'numo/narray'

def invsqrt(x)
  x = Numo::SFloat.cast(x)
  # 型のビット解釈: float -> int32
  x_int = Numo::Int32.from_string(x.to_string)
  y_int = 0x5F3759DF - (x_int >> 1)
  # 型のビット解釈: int32 -> float
  y = Numo::SFloat.from_string(y_int.to_string)

  threehalfs = 1.5
  x2 = x * 0.5
  y = y * (threehalfs - (x2 * y * y)) # 1st iteration
#  y = y * (threehalfs - (x2 * y * y)) # 2nd iteration

  y
end

if __FILE__ == $0
  ave_error = 0.0
  max_error = 0.0

  xs = Numo::SFloat.new(100).seq + 1 # 1から100まで
  ys = 1.0 / Numo::NMath.sqrt(xs)
  fys = invsqrt(xs)

  xs.to_a.zip(ys.to_a, fys.to_a).each do |x, y, fy|
    puts "#{x}, #{y}, #{fy}"
    error = ((fy - y).abs / y) * 100
    ave_error += error
    max_error = error if error > max_error
  end

  ave_error /= xs.size
  puts "ave_error[%] = #{ave_error}, max_error[%] = #{max_error}"
end
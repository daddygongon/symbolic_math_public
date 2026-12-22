File.readlines('hoge.csl').each_with_index do |hoge, i|
   puts "%2d:%s" % [i+1,hoge]
end

puts "
#+OPTIONS: ^:{}
#+STARTUP: indent nolineimages overview num
#+TITLE: d7 old exams
#+AUTHOR: Shigeto R. Nishitani
#+EMAIL:     (concat \"shigeto_nishitani@mac.com\")
#+LANGUAGE:  jp
#+OPTIONS:   H:4 toc:t num:2
#+SETUPFILE: https://fniessen.github.io/org-html-themes/org/setup/html-theme-readtheorg.setup
#+HTML_HEAD: <link rel=\"stylesheet\" type=\"text/css\" href=\".style_w_link_button.css\" />
#+MACRO: dummy_link @@html:<a href=\"#\">$1</a>@@
| 年度 | 種別  | 問題      | 解答例    | 参考資料    |
"


dir = "21_pre"
Dir.glob('*_*').reverse.each do |dir|
  next unless File.directory?(dir)
  line_cont = {prob: [], ans: [], ref: []}
  line = Dir.chdir(dir) do
    year, head = dir.split("_")
    Dir.glob("*.*").each do |file|
      ext = File.extname(file)
      next if %w[.tex .bb .png .html .mw .org].include?(ext)
      link = "[[#{['.', dir, file].join('/')}][#{ext}]]"
      github_link = "[[#{['https://github.com/daddygongon/symbolic_math_public/blob/main/d7_old_exams', dir, file].join('/')}][github]]"
      case file
      when /ans/
        next if ".pdf".include?(ext)
        line_cont[:ans] << link
        line_cont[:ans] << github_link
      when /ref/
        line_cont[:ref] << link
      else
        next if ".pdf".include?(ext)
        line_cont[:prob] << link
        line_cont[:prob] << github_link
      end
    end
    ['20'+year,head, line_cont[:prob].join(','),
     line_cont[:ans].join(','),
     line_cont[:ref].join(',')].join('|')
  end
  puts '|'+line
end

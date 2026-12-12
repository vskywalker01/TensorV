MAIN = paper

compile: $(MAIN).tex
	echo "starting compilation"
	latexmk -pdf -interaction=nonstopmode -synctex=1 -file-line-error -f $(MAIN).tex
	echo "Compilation completed"

clean:
	latexmk -c $(MAIN).tex


.PHONY: site clean

site:
	./bootstrap -q
	redo site

clean:
	./bootstrap -q
	redo clean

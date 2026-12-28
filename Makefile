DATE ?= $(shell date +%F)
PORT ?= 8000

GENERATED := index.html archive.html rss.xml $(wildcard 20*.html)
DERIVED   := static/thumbs static/previews static/display

.DEFAULT_GOAL := build
.PHONY: build publish clean check serve help

build:
	./build

publish: build

clean:
	rm -f $(GENERATED)
	rm -rf $(DERIVED)

check:
	@status=0; \
	for post in posts/20*.org; do \
	  [ -e "$$post" ] || continue; \
	  slug=$$(basename "$$post" .org); \
	  if ! ls images/"$$slug".* >/dev/null 2>&1; then \
	    echo "missing image: $$slug"; status=1; \
	  fi; \
	done; \
	for img in images/*; do \
	  [ -e "$$img" ] || continue; \
	  slug=$$(basename "$$img"); slug=$${slug%.*}; \
	  if [ ! -e "posts/$$slug.org" ]; then \
	    echo "image without post: $$slug"; \
	  fi; \
	done; \
	exit $$status

serve:
	python3 -m http.server $(PORT) --bind 127.0.0.1

help:
	@echo "build    render the site (runs ./build)"
	@echo "publish  same as build"
	@echo "check    report posts without a photograph"
	@echo "serve    preview the site on http://127.0.0.1:$(PORT)/"
	@echo "clean    remove generated HTML and derived images"

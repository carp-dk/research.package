# Build the JOSS paper PDF locally with the official Open Journals toolchain (Inara).
# Requires Docker to be running. Output: paper.pdf next to paper.md.

.PHONY: pdf clean

pdf:
	docker run --rm \
		--volume $(CURDIR):/data \
		--user $$(id -u):$$(id -g) \
		--env JOURNAL=joss \
		openjournals/inara

clean:
	rm -f paper.pdf paper.jats paper.html

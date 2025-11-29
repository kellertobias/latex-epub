FROM texlive/texlive:latest

# Install runtime dependencies
# - make4ht: The build tool
# - ghostscript: For image processing
# - imagemagick: For SVG -> PNG conversion (convert command)
# - zip: For epub packaging (though make4ht has internal zip, sometimes zip is needed)
# - python3: For potential scripting (though lua is used mostly)
RUN apt-get update && apt-get install -y \
    make4ht \
    ghostscript \
    imagemagick \
    zip \
    && rm -rf /var/lib/apt/lists/*

# Fix ImageMagick policy to allow PDF/SVG reading/writing if restricted
# Often ImageMagick disables PDF/PS/SVG for security. We need to enable it.
RUN sed -i 's/rights="none" pattern="PDF"/rights="read|write" pattern="PDF"/' /etc/ImageMagick-6/policy.xml || true
RUN sed -i 's/rights="none" pattern="SVG"/rights="read|write" pattern="SVG"/' /etc/ImageMagick-6/policy.xml || true

# Set up the working directory
WORKDIR /github/workspace

# Copy the configuration files into the container
COPY tex4ht.cfg /opt/latex-epub/tex4ht.cfg
COPY make4ht.lua /opt/latex-epub/make4ht.lua
COPY entrypoint.sh /entrypoint.sh

# Make the entrypoint executable
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]

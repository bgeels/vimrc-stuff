# Helpful VIM Functions and Config Snippets

## Functions

### AlignSmart

**Disclaimer:** ChatGPT 5 wrote this for me.

Pads a series of variable assignments ( via `=` ) or object definitions ( where key value pairs are delimited by either `:` or `=>` ) with spaces to align the rvalues  making the code easier to visually parse.

This can be achieved by visually selecting the lines to apply this to and either running `:AlignSmart` or `:<leader>=`.

![Demo AlignSmart](images/align-smart.gif)

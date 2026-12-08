# PSEARCH

### Description

Incredibly small, easy to use, simple and most importantly easily configurable/easy to add to bash script that searches for specific terms in all your needed linux pakage managers. Displays them or records to file in json format

### Adding a package manager

To add a package manager, enter its way of searching for packages(or grep if there is no native one) with its name in json format to protocols.json.
After this, reruning compile.py will output a bash script with your protocol included and being able to be chosen with -[first letter of package manager name] or --[package manager name] as an option

### Usage

\*Note: single letter options without arguments can be combined, egz: -psM

\*Note2: multiple package managers can be searched simultaniusly for egz: -ps or -p -s

`pserch [PROTOCOL] -K=[SEARCH_PHRASE] [ADDITIONAL_OPTIONS]`

- PROTOCOL
  - `-a --all` search every package manager
  - `-[first_letter_of_manager] --[manager]` search this manager
    egz:
    - `-p --pacman` search pacman package manager
- SEARCH_PHRASE
  - any phrase to look for
- ADDITIONAL_OPTIONS
  - `-O=[filename] --out=[filename]` filename defines the outfile for the data
  - `-E=[filename] --error=[filename]` filename defines the outfile for errors
  - `-M --mute` Doesn't output to stdout, only if chosen to file
- Egzample
  - `pserch -spM -K=kitty -O=out.log`
  - `cat out.log` ->
    `{
pacman:[
kitty
kitty-shell-integration
kitty-terminfo
],
snap:[
],
}`

### Security implications

Since it runs a raw bash command with a user entered variable, it will be prone to shell injection, for this reason 🔴<b>if you missuse it with setting wrong app permisions, it's your fault</b>🔴

### Support:

This branch currently supports only:

- pacman(+yay)
- flatpak
- snap

### ToDo:

- Add commas between individual json list items to make it fully supported [ X ]
- Add deployment line to compile python [ X ]
- Add deployability to aur [ ]
- Add github actions pipeline [ ]
- Add blank output removal, help flag etc... [ ]
- Fix error piping on failed querry [ ]
- Add support for spaces in keyword searches
- Add support for more package managers [ ]

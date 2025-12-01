# Installing Docsify 🚀
## Generating docs for your repos locally 
<p align="right"><button onclick="generatePDF()" style="background-color: #42b983; color: white; padding: 10px 10px; border: none; border-radius: 4px; cursor: pointer; text-align: center; font-size: 8px; width: 60px;">Download PDF</button></p>

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![GitHub Stars](https://img.shields.io/github/stars/innersource-nn/dpcr-play?style=social)](https://github.com/innersource-nn/dpcr-play/)

<p align="center">
  <img src="icon.svg" alt="Docsify" width="100">
</p>

## 💫 Overview

This is the bootstrap script to 'Docsify' your repo. The script will install a bunch of tools for your local env to serve such documentation

## 🔧 Purpose

Create documentation folder to serve docs site generated from README.md files.

> 📔 
> 1. Only for Macbook
> 2. No theme switching

## 🔱 Prerequisites
1. Macbook, shell (preference to Zsh + Oh My Zsh) and some basics understanding of scripting.
1. Create markdown (md) files for every repo in both the root folder of your repo and any directory where docs is needed.

## ✨ Features

- 🏊 **Crawl all markdown(.md) files** - Crawl through all markdown to generate pages
- 📇 **Side Bar navigation** - Create Navigation bar to navigate your project docs
- 🎨 **Multiple flags commands** - Ability to install, start, stop and get the status of the service running
- 🔐 **Images crawling** - Ability to crawl across your repo to 'discover' images part of your markdown
- ❗ **Docs excluded from git** - .gitignore will ignore generated docs folder, if needed you will need comment out this line inside the file
- :octocat: **Github plugin Edit** - Allow any pages to have the GitHub Edit functionality
- 📠 **PDF upload** - Allow button to upload pages as PDF
- 🌚 **DarkLight Theme** - Allow button to change theme for pages

## 🚀 Quick Start
Depending how you want to use this repo, navigate to your docsify directory to find the script called serve-docs.sh
You can use this repo as you wish, the easiest way will be to add it as submodule inside your own repo.

```bash

git submodule add https://github.com/innersource-nn/dpcr-docsify.git

```

```bash
#depending on your integration
cd dpcr-docsify/docsify #if use as submodule

chmod +x serve-docs.sh
./serve-docs.sh install
./serve-docs.sh start

```

The script output will give you all the information needed to get your docs to be serve locally such as http://localhost:3000


## 🤖 Future Improvements

### Script Enhancements
- [ ] Use images in place to avoid having two versions of images
- [ ] Add possibility to get multiple server running to serve pages on different ports
- [ ] Add exclude file to select to excluse some folders from navbar
- [ ] Move script to Rust, GoLang or Python for portability
- [ ] CI/CD implementation
- [ ] Create contribution guidelines
- [ ] Add multi-language support for documentation
- [ ] Pick style for output of docs
- [ ] Pick folder for docs
- [ ] Add GitHub Discussion to allow communication and collaboration
- [ ] Add modules and style selector, such as GitHub pages ...
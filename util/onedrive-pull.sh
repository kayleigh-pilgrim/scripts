#!/bin/bash

rclone copy onedrive: "$HOME/.onedrive" --progress --create-empty-src-dirs --transfers 4 --checkers 8

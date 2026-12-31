#!/usr/bin/perl

# To stash your code (like git add . + git commit):
# ipswich stash

# To fetch your stashed code:
# ipswich gimme

# Ipswich also comes in another flavor — a Git wrapper.
# To enable this, run this in your shell: `export IPSWICH_USE_GIT=1`
# Now, `stash` runs `git add .` and commits them with a generic commit message;
# `gimme` runs `git reset --hard` on your last commit;
# and you get a new command! `welcome x` runs `git add x` and `git commit -m "added x"`. 

# Ipswich is licensed under the AGPL-3.0; do whatever the fuck you want, kille.

# Written by Reece Turner

use strict; use warnings;
use feature 'say';
use Path::Tiny;
use List::Util qw(any);
use Archive::Zip;

my @arguments = @ARGV;

# I'll make this recursive in the future 
# — even small projects can be nested.
my @allFiles = glob('*');

sub stash {
    my $zip = Archive::Zip->new();
    for my $file (@allFiles) {
        next if grep { $_ eq $file } qw [ipswich.zip DS_Store ];
        $zip->addFile($file);
    }
    $zip->writeToFileNamed('ipswich.zip');
}

sub gimme {
    my $zip = Archive::Zip->new();
    $zip->read('ipswich.zip');
    for my $member ($zip->members()) {
        $zip->extractMember($member);
    }
}

sub gitStash {
    system('git add . && git commit -m "ipswich stash"');
}

sub gitGimme {
    my $lastCommit = `git log -1 --format=%H`;
    chomp $lastCommit;
    system("git reset --hard $lastCommit");
}

sub gitWelcome {
    my $file = shift;
    unless ( -e $file ) {
        say "$file doesn't exist.";
    }
    `git add $file`; 
    `git commit -m "added $file"`;
}

sub printUsage {
    my $using_git = shift;

    say "That command doesn't exist.";

    if ( $using_git ) {
        say "To add all files and commit them, use the 'stash' command.
          To go back to your last commit (with git reset --hard), use the 'gimme' command.
          To add and commit a single file, use the 'welcome' command: 'welcome README.md'";
    } else {
        say "  To stash your code, use the 'stash' command.

      To retrieve your stashed code, use the 'gimme' command.";
    }

    say "You can find a more in-depth guide here: https://github.com/chomp-it/Ipswich/blob/main/README.md";
}

my $request = @arguments ? lc($arguments[0]) : '';

my $use_git = $ENV{'IPSWICH_USE_GIT'};

if ( $request eq "stash" ) {
    $use_git ? gitStash() : stash();
} elsif ( $request eq "gimme" ) {
    $use_git ? gitGimme() : gimme();
} elsif ( $request eq "welcome" ) {
    unless ( $use_git ) {
        say "The welcome command is only available when using Ipswich as a Git wrapper.";
        exit 1;
    }
    gitWelcome($arguments[1]);
} else {
    printUsage($use_git);
}

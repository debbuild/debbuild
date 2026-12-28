use strict;
use warnings;
use File::Temp qw(tempfile);
use Test2::V0;

plan 3;

my ($spec, $path) = tempfile(SUFFIX => '.spec', UNLINK => 1);
print $spec <<'SPEC';
Name: conditional-test
Packager: Example
Version: 1
Release: %{?packager}.%{?packager:yes}%{!?packager:no}
SPEC
close $spec or die "Could not write $path: $!";

open my $list, '-|', './debbuild.out', '-v', '--showpkgs', $path or die $!;
my $packages = do { local $/; <$list> };
close $list or die "debbuild --showpkgs failed";
like($packages, qr/^conditional-test-1-Example\.yes\.sdeb$/m,
     'conditional macros can read a Packager tag');

chomp(my $epoch = `./debbuild.out --define 'epoch 0' --eval '%{?epoch}:%{?epoch:set}%{!?epoch:unset}'`);
is($epoch, '0:set', 'a zero epoch is defined');

chomp(my $missing = `./debbuild.out --eval '%{?missing_tag}:%{?missing_tag:set}%{!?missing_tag:unset}'`);
is($missing, ':unset', 'an unknown macro is still undefined');

# SPDX-License-Identifier: GPL-3.0-or-later
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.

# Static checks of the templates; Koha does not need to be installed.

use strict;
use warnings;

use Test::More;
use File::Basename qw(dirname);
use File::Spec;

my $dir = File::Spec->catdir( dirname(__FILE__), '..', 'src', 'Koha', 'Plugin', 'VendorAcquisition' );

opendir my $dh, $dir or die "Cannot open $dir: $!";

# order_internalnote.tt renders the text of an order note, not a page.
my @templates = sort grep { /\.tt\z/ && $_ ne 'order_internalnote.tt' } readdir $dh;
closedir $dh;
ok( scalar @templates, 'found templates to check' );

sub slurp {
    my ($name) = @_;
    open my $fh, '<:encoding(UTF-8)', File::Spec->catfile( $dir, $name ) or die "Cannot read $name: $!";
    local $/;
    return <$fh>;
}

for my $name (@templates) {
    my $tt = slurp($name);

    # Koha can enforce a Content-Security-Policy that blocks inline scripts
    # and styles without the nonce.
    my @untagged = grep { !/nonce=|\[% nonce \| \$raw %\]/ } $tt =~ /(<(?:script|style)\b[^>]*>)/g;
    is_deeply( \@untagged, [], "$name: every inline <script> and <style> carries a CSP nonce" );

    unlike( $tt, qr/\son(?:click|change|submit|input|keyup|keydown|load)\s*=/i, "$name: no inline event handlers (blocked by CSP)" );
}

# Forms that submit data must carry a CSRF token.
for my $name ( 'configure.tt', 'receive.tt' ) {
    like( slurp($name), qr/csrf-token\.inc/, "$name: form includes a CSRF token" );
}

done_testing();

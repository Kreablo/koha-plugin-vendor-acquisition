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

# Loads the plugin.  Needs a Koha environment (e.g. koha-testing-docker),
# so it is skipped where Koha is not installed.

use strict;
use warnings;

use Test::More;
use FindBin qw($Bin);
use lib "$Bin/../src";

BEGIN {
    eval { require Koha::Plugins::Base; 1 }
        or plan skip_all => 'Koha is not available';
}

plan tests => 3;

my $class = 'Koha::Plugin::VendorAcquisition';
use_ok($class);

my ( $metadata, $version );
{
    no strict 'refs';
    $metadata = ${"${class}::metadata"};
    $version  = ${"${class}::VERSION"};
}

is( $metadata->{version}, $version, 'metadata version matches $VERSION' );
ok( $class->can('api_routes') && $class->can('vendor_order_receive') && $class->can('configure'), 'provides its plugin methods' );

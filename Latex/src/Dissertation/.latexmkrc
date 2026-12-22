add_cus_dep('acn', 'acr', 0, 'run_makeglossaries');
add_cus_dep('glo', 'gls', 0, 'run_makeglossaries');
$clean_ext .= ' acn acr alg glo gls glg';

sub run_makeglossaries {
    my ($name, $directory) = fileparse($_[0]);
    return system('makeglossaries', '-d', $directory, $name);
}

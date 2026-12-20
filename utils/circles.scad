$fn = $preview ? 16 : 128;

module ring(outer_radius, inner_radius, center=true) {
    difference() {
        circle(r=outer_radius, center=center);
        circle(r=inner_radius, center=center);
    }
}

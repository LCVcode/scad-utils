def load_scad_console() -> list[str]:
    with open("cat-box-scad-console.txt") as f:
        lines = f.readlines()
    return lines


def solve_linear_material_counts(
    given_lengths: list[float], stock_length: float
) -> list[list[float]]:
    """
    Calculates the breakdown of stock material required to accommodate a given
    list of lengths.  It's a linear packing problem.

    Args:
        given_lengths: List of lengths to include.
        stock_length: Length of raw material for purchase (in feet).

    Returns:
        breakdown: List of lists of floats showing material length breakdown.

    Raises:
        ValueError: If given_lengths is empty.
        ValueError: If max of given_lengths is greater than stock_length.
    """
    if not len(given_lengths):
        raise ValueError("given_lengths cannot be empty.")

    stock_length *= 304.8  # Foot to mm conversion
    given_lengths = sorted(given_lengths)
    breakdown = []

    if stock_length < given_lengths[-1]:
        raise ValueError(
            f"Stock_length of {stock_length} is too short for maximum material length of {given_lengths[-1]}"
        )

    while len(given_lengths):
        i = len(given_lengths) - 1
        working_length = stock_length
        working_lengths = []

        while i >= 0 and len(given_lengths):
            if given_lengths[i] < working_length:
                length = given_lengths.pop(i)
                working_length -= length
                working_lengths.append(length)
            i -= 1

        breakdown.append(working_lengths)

    return breakdown


def main() -> None:
    # Lengths of purchasable materials in feet
    stock_lengths = {
        "2x4": 8,
        "2x2": 8,
        "Furring strip": 6,
    }

    # Read OpenSCAD console file and extract a map of materials
    lines = [
        line.replace('"', "")
        for line in load_scad_console()
        if line.startswith("ECHO")
    ]
    materials = [report[6:-1].split(", ") for report in lines]

    # Isolate linear materials
    linear_material_reports = [mat for mat in materials if len(mat) == 2]
    linear_materials = dict()
    for item, length in linear_material_reports:
        lengths = linear_materials.get(item, [])
        lengths.append(float(length))
        linear_materials[item] = lengths

    # Generate material breakdowns
    shared_items = linear_materials.keys() & stock_lengths.keys()
    for item in sorted(shared_items):
        print("\n", item.title())
        lengths = linear_materials[item]
        breakdown = solve_linear_material_counts(lengths, stock_lengths[item])
        print(f"  Required {item.lower()} materials: {len(breakdown)}")
        print("   Breakdown:")
        for combo in breakdown:
            used_length = sum(combo)
            percentage_used = used_length / (stock_lengths[item] * 304.8)
            usage_str = f"Usage: {round(percentage_used*100, 2)}%".ljust(13)
            count_str = f"Count: {len(combo)}".ljust(9)
            print("\t", " | ".join([usage_str, count_str, str(combo)]))


if __name__ == "__main__":
    main()

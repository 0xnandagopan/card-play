use assist::deal_hands_commitment;

fn main(
    player_salts: [Field; 4],
    shuffled_deck: [Field; 108],
    claimed_commitments: pub [Field; 4],
) {
    // Slice and Hash the deal cards
    let true_commitments = deal_hands_commitment(shuffled_deck, player_salts);

    // Ensure the off-chain claims match the in-circuit truth
    for i in 0..4 {
        assert(
            true_commitments[i] == claimed_commitments[i],
            "[ERR: Dealing]: Commitments do not match!",
        );
    }
}

use assist::constrain_deck_integrity;

fn main(original_deck: pub [Field; 108], shuffled_deck: [Field; 108]) {
    constrain_deck_integrity(original_deck, shuffled_deck);
}

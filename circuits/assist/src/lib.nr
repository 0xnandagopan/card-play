use dep::std;

global GAMMA: Field = 12345;
global NUM_PLAYERS: u32 = 4; // Number of players
global CARDS_PER_PLAYER: u32 = 7; // Number of cards per player

#[export]
pub fn shuffle_deck(original_deck: [Field; 108], seed: Field) -> [Field; 108] {
    // SHUFFLE_ACTION: follows Fisher-Yates fed by an input random seed
    let mut deck: [Field; 108] = original_deck;
    for n in 0..deck.len() {
        let i = deck.len() - 1 - n;
        let rng = std::hash::pedersen_hash([seed, i as Field]);
        let j = rng as u32 % (i + 1);
        let mut selected_value: Field = 0;
        for k in 0..(i + 1) {
            selected_value += deck[k] * ((k == j) as Field);
        }
        for k in 0..(i + 1) {
            deck[k] = deck[k] * (((k != i) & (k != j)) as Field)
                + deck[i] * ((k == j) as Field)
                + selected_value * (((k == i) & (k != j)) as Field);
        }
    }
    deck
}

pub fn constrain_deck_integrity<let N: u32>(original_deck: [Field; N], shuffled_deck: [Field; N]) {
    assert(original_deck.len() == shuffled_deck.len(), "[ERR: Deck]: Deck length mismatch!");
    let gamma = std::hash::pedersen_hash([GAMMA]);
    let mut expected_product: Field = 1;
    let mut actual_product: Field = 1;
    for i in 0..original_deck.len() {
        expected_product *= (gamma + original_deck[i]);
        actual_product *= (gamma + shuffled_deck[i]);
    }
    assert(expected_product == actual_product, "[ERR: Deck]: Deck integrity compromised!");
}

#[export]
pub fn deal_hands(shuffled_deck: [Field; 108]) -> [[Field; CARDS_PER_PLAYER]; NUM_PLAYERS] {
    let mut hands: [[Field; CARDS_PER_PLAYER]; NUM_PLAYERS] = [[0; CARDS_PER_PLAYER]; NUM_PLAYERS];
    for p in 0..NUM_PLAYERS {
        for c in 0..CARDS_PER_PLAYER {
            let deck_index = (p * CARDS_PER_PLAYER) + c;
            hands[p][c] = shuffled_deck[deck_index];
        }
    }
    hands
}

#[export]
pub fn calculate_hand_commitment(salt: Field, cards: [Field; 7]) -> Field {
    let mut payload: [Field; 8] = [0; 8];
    payload[0] = salt;
    for i in 0..CARDS_PER_PLAYER {
        payload[i + 1] = cards[i];
    }
    std::hash::pedersen_hash(payload)
}

pub fn deal_hands_commitment(
    shuffled_deck: [Field; 108],
    player_salts: [Field; NUM_PLAYERS],
) -> [Field; NUM_PLAYERS] {
    let mut hand_commitments: [Field; NUM_PLAYERS] = [0; NUM_PLAYERS];
    for p in 0..NUM_PLAYERS {
        let mut hash_payload: [Field; 8] = [0; 8];
        hash_payload[0] = player_salts[p];
        for c in 0..CARDS_PER_PLAYER {
            let deck_index = (p * CARDS_PER_PLAYER) + c;
            hash_payload[c + 1] = shuffled_deck[deck_index];
        }
        hand_commitments[p] = std::hash::pedersen_hash(hash_payload);
    }

    hand_commitments
}

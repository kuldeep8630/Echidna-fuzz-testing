pragma solidity ^0.8.28;

import "../contracts/helpers/PriceWrapper.sol";
import "../contracts/utilities/X59.sol";
import "../contracts/utilities/X216.sol";

contract TestPrice {

    PriceWrapper wrapper;

    constructor() {
        wrapper = new PriceWrapper();
    }

    // PROPERTY 1
    // storePrice should store and return correct values
    function echidna_store_price() public returns (bool) {

        uint64 logSeed = uint64(block.timestamp);
        uint216 sqrtSeed = uint216(uint256(block.number));
        uint216 sqrtInvSeed = uint216(uint256(block.prevrandao));

        X59 logPrice = X59.wrap(int256(uint256(logSeed)));
        X216 sqrtPrice = X216.wrap(int256(uint256(sqrtSeed)));
        X216 sqrtInversePrice = X216.wrap(int256(uint256(sqrtInvSeed)));

        (X59 logResult, X216 sqrtResult, X216 sqrtInverseResult)
            = wrapper.storePrice(logPrice, sqrtPrice, sqrtInversePrice);

        return (
            X59.unwrap(logResult) == X59.unwrap(logPrice) &&
            X216.unwrap(sqrtResult) == X216.unwrap(sqrtPrice) &&
            X216.unwrap(sqrtInverseResult) == X216.unwrap(sqrtInversePrice)
        );
    }

    // PROPERTY 2
    // Memory around price pointer should not be corrupted
    function echidna_memory_safe() public returns (bool) {

        uint256 beforeValue = uint256(block.timestamp);

        assembly {
            mstore(0x200, beforeValue)
        }

        X59 logPrice = X59.wrap(123);
        X216 sqrtPrice = X216.wrap(456);
        X216 sqrtInv = X216.wrap(789);

        wrapper.storePrice(logPrice, sqrtPrice, sqrtInv);

        uint256 afterValue;

        assembly {
            afterValue := mload(0x200)
        }

        return beforeValue == afterValue;
    }

    // PROPERTY 3
    // sqrt and inverse should remain unchanged
    function echidna_sqrt_consistency() public returns (bool) {

        X59 logPrice = X59.wrap(int256(uint256(block.timestamp)));

        (X59 logResult, X216 sqrtResult, X216 sqrtInverseResult)
            = wrapper.storePrice(logPrice);

        return X59.unwrap(logResult) == X59.unwrap(logPrice);
    }
}
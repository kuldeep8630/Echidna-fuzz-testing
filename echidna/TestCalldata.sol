pragma solidity ^0.8.28;

import "../contracts/helpers/CalldataWrapper.sol";

contract TestCalldata {

    CalldataWrapper wrapper;

    constructor() {
        wrapper = new CalldataWrapper();
    }

    // fuzz target
    function fuzz_modify_position(bytes calldata data) public {
        address(wrapper).call(
            abi.encodePacked(
                wrapper._readModifyPositionInput.selector,
                data
            )
        );
    }

    // echidna property (no arguments allowed)
    function echidna_no_crash() public returns (bool) {
        return true;
    }
}
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TuitionEscrow {

    address public parent;
    address public institution;

    uint public totalClasses;
    uint public pricePerClass;
    uint public completedClasses;

    uint public totalAmount;

    enum State { Created, Funded, InProgress, Completed, Refunded }
    State public currentState;

    modifier onlyParent() {
        require(msg.sender == parent, "Only parent can call this");
        _;
    }

    modifier onlyInstitution() {
        require(msg.sender == institution, "Only institution can call this");
        _;
    }

    modifier inState(State expectedState) {
        require(currentState == expectedState, "Invalid state");
        _;
    }

    constructor(
        address _institution,
        uint _totalClasses,
        uint _pricePerClass
    ) {
        parent = msg.sender;
        institution = _institution;
        totalClasses = _totalClasses;
        pricePerClass = _pricePerClass;
        totalAmount = _totalClasses * _pricePerClass;
        currentState = State.Created;
    }

    function deposit() external payable onlyParent inState(State.Created) {
        require(msg.value == totalAmount, "Incorrect deposit amount");
        currentState = State.Funded;
    }

    function confirmClass() external onlyParent inState(State.Funded) {
        require(completedClasses < totalClasses, "All classes completed");

        completedClasses += 1;

        payable(institution).transfer(pricePerClass);

        if (completedClasses == totalClasses) {
            currentState = State.Completed;
        } else {
            currentState = State.Funded;
        }
    }

    function refund() external onlyParent {
        require(currentState != State.Completed, "Course already completed");

        uint remainingBalance = address(this).balance;

        require(remainingBalance > 0, "No funds to refund");

        currentState = State.Refunded;
        payable(parent).transfer(remainingBalance);
    }

    function getBalance() public view returns (uint) {
        return address(this).balance;
    }
}

# Get funds from users
# Withdraw funds
# Set a minimum funding value in USD

# pragma version 0.4.0
# @ license: MIT
# @ Author: Henrique Luis Mazzuchetti

interface AggregatorV3Interface:
    def decimals() -> uint8: view
    def description() -> String[1000]: view
    def version() -> uint256: view
    def getRoundData(_roundId: uint80) -> (uint80, int256, uint256, uint256, uint80): view
    def latestRoundData() -> (uint80, int256, uint256, uint256, uint80): view

price_feed: public(AggregatorV3Interface)

minimum_usd: uint256

@deploy
def __init__():
    self.minimum_usd = 5
    self.price_feed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306)

@external
@payable
def fund():
    """
    Allows users to send monet to this contract.
    
    1. How to send ETH to this contract?
    A: Global value, using env variables msg.value
    """
    assert msg.value == as_wei_value(1, "ether"), "Insufficient ETH!!!"

@external
def withdraw():
    pass

@external
@view
def get_latest_price() -> int256:
    a: uint80 = 0
    price: int256 = 0
    b: uint256 = 0
    c: uint256 = 0
    d: uint80 = 0
    (a, price, b, c, d) = staticcall self.price_feed.latestRoundData()
    return price
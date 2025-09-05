# pragma version 0.4.0

"""
@title Buy Me A Coffee! 
@license MIT
@author Henrique Luis Mazzuchetti
"""

interface AggregatorV3Interface:
    def decimals() -> uint8: view
    def description() -> String[1000]: view
    def version() -> uint256: view
    def getRoundData(_roundId: uint80) -> (uint80, int256, uint256, uint256, uint80): view
    def latestRoundData() -> (uint80, int256, uint256, uint256, uint80): view

# Constant and immutable variables - gas efficient
PRICE_FEED: public(immutable(AggregatorV3Interface)) # 0x694AA1769357215DE4FAC081bf1f309aDC325306
MINIMUM_USD: public(constant(uint256)) = 5
OWNER: public(immutable(address))
PRECISION: constant(uint256) = (10**18)*(10**8)

# Storage variables - This can cost a lot of gas!
funders: public(DynArray[address, 1000])
funders_to_amount: public(HashMap[address, uint256])

@deploy
def __init__(price_feed_address : address):
    PRICE_FEED = AggregatorV3Interface(price_feed_address)
    OWNER = msg.sender

@external
@payable
def fund():
    self._fund()

@internal
@payable
def _fund():
    """
    Allows users to send monet to this contract.
    
    1. How to send ETH to this contract?
    A: Global value, using env variables msg.value
    """
    assert self._is_sent_value_enough(msg.value), "Insufficient ETH!!!"
    self.funders.append(msg.sender)
    self.funders_to_amount[msg.sender] += msg.value

@external
def withdraw():
    assert msg.sender == OWNER, "You don't have permission to withdraw from this contract!"
    raw_call(OWNER, b"", value = self.balance)
    self.funders = []

@internal
@view
def get_latest_price() -> int256:
    a: uint80 = 0
    price: int256 = 0
    b: uint256 = 0
    c: uint256 = 0
    d: uint80 = 0
    (a, price, b, c, d) = staticcall PRICE_FEED.latestRoundData()
    return price

@internal
@view
def get_minimum_amount_in_wei(min_amount_in_usd: uint256) -> uint256:
    """
    Converte um valor em USD para o equivalente em Wei,
    usando o preço do Chainlink ETH/USD (8 casas decimais).
    """
    # Preço de 1 ETH em USD * 10^8
    eth_price: uint256 = convert(self.get_latest_price(), uint256)

    # Converte USD -> Wei
    # Formula: (USD * 10^18 * 10^8) / eth_price
    # Multiplica por 10^8 para compensar os decimais do Chainlink
    wei_amount: uint256 = (min_amount_in_usd * PRECISION) // eth_price

    return wei_amount

@internal
@view
def _is_sent_value_enough(sent_value : uint256) -> bool:
    return sent_value >= self.get_minimum_amount_in_wei(MINIMUM_USD)

@external
@payable
def __default__():
    self._fund()
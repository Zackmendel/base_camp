1. Open project using WSL in terminal
2. Create a contracts folder
3. cd to contract folder
4. Run:
    curl -L https://foundry.paradigm.xyz | bash
    This downloads forge file to be installed. Forge is used for building our contract.
5. RUN:
    foundryup
    This installs foundry
6. RUN:
    forge init --no-git
    This initializes the project with a template
7. Edit Counter.sol contract to suit taste or create a new one, and delete this sample. Remember to generate test and scripts for it and update the files as required.
8. RUN:
    forge build
    This builds the project
9. If you want to test, RUN: forge test
10. Create .env file with the following variables:
        PRIVATE_KEY="your_private_key"
        BASE_RPC_URL="https://mainnet.base.org"
        # BASE_SEPOLIA_RPC_URL="https://sepolia.base.org"
        BASE_SEPOLIA_RPC_URL="alchemy_for_base"
        BASESCAN_API_KEY="used_etherscan_api_key_here"
11. RUN:
    source .env
    This allows the command see your .env variables
12. To deploy the contract RUN:
    forge create ./src/Greeting.sol:Greeter \  
    --rpc-url $BASE_SEPOLIA_RPC_URL \
    --broadcast \
    --private-key $PRIVATE_KEY \ 
    --constructor-args "Hello Bas Builder"

    Edit the above to suit the contract to be deployed, this deploys contract to sepolia
13. Copy contract address
14. To verify contract onchain, RUN:
    forge verify-contract   --chain base-sepolia   0x4a2178269cBf032A877ea6DFD494767068EDdBA1   ./src/Greeting.sol:Greeter   --verifier etherscan   --etherscan-api-key $BASESCAN_API_KEY   --constructor-args $(cast abi-encode "constructor(string)" "Hello Bas Builder")
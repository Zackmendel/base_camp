import { useReadContract, useWriteContract, useWaitForTransactionReceipt } from "wagmi";
import { FAMILY_MANAGER_CONTRACT, FAMILY_MANAGER_CONTRACT_ABI } from "../contracts/family_manager";
import { baseSepolia } from "wagmi/chains";

export const useFamilyManager = () => {
  const readConfig = {
    address: FAMILY_MANAGER_CONTRACT,
    abi: FAMILY_MANAGER_CONTRACT_ABI,
    chainId: baseSepolia.id,
  };
}
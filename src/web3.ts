import Eth from 'web3-eth';
import * as utils from 'web3-utils';

// web3 1.x without the unused bzz and shh modules
export default class Web3 {
    public readonly utils = utils;
    public readonly eth: Eth;

    constructor(provider: string) {
        this.eth = new Eth(provider);
    }
}

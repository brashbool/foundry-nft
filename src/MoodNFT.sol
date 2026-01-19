//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {ERC721} from "@openzeppelin/token/ERC721/ERC721.sol";
import {Base64} from "@openzeppelin/utils/Base64.sol";

contract MoodNFT is ERC721 {
    //errors
    error MoodNFT__CantFlipMoodIfNotOwner();

    uint256 private tokenCounter;
    string private sadSvgImageUri;
    string private happySvgImageUri;

    enum Mood {
        HAPPY,
        SAD
    }
    mapping(uint256 => Mood) private tokenIdToMood;

    constructor(
        string memory sSvgImageUri,
        string memory hSvgImageUri
    ) ERC721("MoodNFT", "MN") {
        tokenCounter = 0;
        sadSvgImageUri = sSvgImageUri;
        happySvgImageUri = hSvgImageUri;
    }

    function mintNft() public {
        _safeMint(msg.sender, tokenCounter);
        tokenIdToMood[tokenCounter] = Mood.HAPPY;
        tokenCounter++;
    }

    function flipMood(uint256 tokenId) public {
        if (
            getApproved(tokenId) != msg.sender && ownerOf(tokenId) != msg.sender
        ) {
            revert MoodNFT__CantFlipMoodIfNotOwner();
        }

        if (tokenIdToMood[tokenId] == Mood.HAPPY) {
            tokenIdToMood[tokenId] = Mood.SAD;
        } else {
            tokenIdToMood[tokenId] = Mood.HAPPY;
        }
    }

    function _baseURI() internal pure override returns (string memory) {
        return "data:application/json;base64,";
    }

    function tokenURI(
        uint256 tokenId
    ) public view override returns (string memory) {
        string memory imageURI;
        if (tokenIdToMood[tokenId] == Mood.HAPPY) {
            imageURI = happySvgImageUri;
        } else {
            imageURI = sadSvgImageUri;
        }
        return
            string(
                abi.encodePacked(
                    _baseURI(),
                    Base64.encode(
                        bytes(
                            abi.encodePacked(
                                '{"name": "',
                                name(),
                                '", "description": "An NFT that reflects the owners mood.", "attributes": [{"trait_type": "moodiness", "value": 100}], "image": "',
                                imageURI,
                                '"}'
                            )
                        )
                    )
                )
            );
    }
}

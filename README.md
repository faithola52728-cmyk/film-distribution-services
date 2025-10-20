# Film Distribution Services

This project implements a decentralized solution for film distribution companies to manage content licensing, territorial rights, marketing coordination, and revenue collection. The smart contract provides comprehensive tracking across multiple territories and revenue streams.

## Core Features

- Film catalog registration with producer and distributor details
- Territory-based rights licensing with exclusive/non-exclusive options 
- Marketing campaign management with budget tracking
- Multi-channel revenue collection (box office, streaming, other)
- Automatic revenue aggregation and territory conflict prevention

## Technical Notes

Uses composite map keys for territory-specific data storage and implements proper authorization checks for campaign management. The contract handles exclusive licensing conflicts and maintains comprehensive audit trails with stacks-block-height timestamps.

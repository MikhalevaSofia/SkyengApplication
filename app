from telethon.sync import TelegramClient
from telethon.tl.functions.channels import GetParticipantsRequest
from telethon.tl.types import ChannelParticipantsSearch
api_id = 15781120
api_hash = '26e4a8918da87a1d6e90782399f5185b'
phone = '+79994445736'  # ЗАМЕНИ НА СВОЙ (формат +71234567890)
client = TelegramClient('session_name', api_id, api_hash)
async def main():
    await client.start(phone=phone)
    dialogs = await client.get_dialogs()
    groups = [d for d in dialogs if d.is_group or d.is_channel]
    for group in groups:
        try:
            participants = []
            offset = 0
            limit = 100
            while True:
                users = await client(GetParticipantsRequest(
                    channel=group.entity,
                    filter=ChannelParticipantsSearch(''),
                    offset=offset,
                    limit=limit,
                    hash=0
                ))
                if not users.users:
                    break
                participants.extend(users.users)
                offset += len(users.users)
            filename = f"{group.name}_members.csv".replace(" ", "_")
            with open(filename, "w", encoding='utf-8') as f:
                f.write("username,user_id,first_name,last_name\\n")
                for user in participants:
                    f.write(f"{user.username or ''},{user.id},{user.first_name or ''},{user.last_name or ''}\n")
            print(f"Группа '{group.name}': {len(participants)} участников выгружено.")
        except Exception as e:
            print(f"Ошибка при выгрузке из группы '{group.name}': {e}")
with client:
    client.loop.run_until_complete(main())

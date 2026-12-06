from unittest import IsolatedAsyncioTestCase

from channels.layers import InMemoryChannelLayer

from .consumers import CalendarConsumer


class CalendarConsumerTest(IsolatedAsyncioTestCase):
    async def test_disconnect_accepts_code_keyword_and_leaves_group(self):
        consumer = CalendarConsumer()
        layer = InMemoryChannelLayer()
        consumer.channel_layer = layer
        consumer.channel_name = await layer.new_channel()
        consumer.room_group_name = "calendar_updates"
        await layer.group_add(consumer.room_group_name, consumer.channel_name)

        await consumer.disconnect(code=1000)
        self.assertNotIn(consumer.room_group_name, layer.groups)

    async def test_receive_ignores_binary_frames(self):
        consumer = CalendarConsumer()
        await consumer.websocket_receive({"bytes": b"ignored"})
